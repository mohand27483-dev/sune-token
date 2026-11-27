import UIKit
import SwiftUI

struct AccountCard: View {
    let account: Account
    @EnvironmentObject var store: AccountStore
    @State private var copied = false
    @State private var showFull = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AsyncImage(url: account.user.avatarURL) { img in
                    img.resizable().scaledToFill()
                } placeholder: { Color.purple.opacity(0.3) }
                .frame(width: 46, height: 46).clipShape(Circle())
                .overlay(Circle().stroke(.white.opacity(0.15)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(account.user.display).font(.headline)
                    Text("#\(account.user.discriminator ?? "0") · \(account.user.id)")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Circle().fill(account.token.expired ? .orange : .green).frame(width: 8, height: 8)
            }

            Text(showFull ? account.token.accessToken : masked)
                .font(.system(.caption2, design: .monospaced))
                .lineLimit(showFull ? nil : 1).truncationMode(.middle)
                .foregroundStyle(.secondary)
                .onTapGesture { withAnimation { showFull.toggle() } }

            HStack(spacing: 8) {
                Button { copy() } label: {
                    Label(copied ? "تم النسخ" : "نسخ التوكن", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.subheadline.bold()).frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(copied ? Color.green.opacity(0.2) : Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Button { store.delete(account) } label: {
                    Image(systemName: "trash").padding(10).background(Color.red.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.08)))
    }

    private var masked: String {
        let t = account.token.accessToken
        return t.count > 24 ? "\(t.prefix(12))••••\(t.suffix(8))" : t
    }

    private func copy() {
        UIPasteboard.general.string = account.token.accessToken
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { withAnimation { copied = false } }
    }
}

import SwiftUI

struct TokenCard: View {
    let entry: TokenEntry
    @EnvironmentObject var store: Store
    @State private var profile: DiscordProfile?
    @State private var copied = false
    @State private var reveal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                avatar
                VStack(alignment: .leading, spacing: 3) {
                    Text(profile?.display ?? entry.label).font(.headline)
                    Text(profile.map { "#\($0.discriminator ?? "0") · \($0.id)" } ?? entry.addedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                Image(systemName: "seal.fill").foregroundStyle(Theme.crimson)
            }

            Text(reveal ? entry.token : masked)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary).lineLimit(reveal ? nil : 1)
                .truncationMode(.middle)
                .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { reveal.toggle() } }

            HStack(spacing: 8) {
                Button { copy() } label: {
                    Label(copied ? "تم النسخ" : "نسخ التوكن", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.subheadline.bold()).frame(maxWidth: .infinity).padding(.vertical, 11)
                        .background(copied ? Color.green.opacity(0.22) : Theme.crimson.opacity(0.18))
                        .foregroundStyle(copied ? .green : Theme.ember)
                        .clipShape(RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(Pressable())

                Button { store.delete(entry) } label: {
                    Image(systemName: "trash").padding(11)
                        .background(Color.red.opacity(0.14), in: RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(Pressable())
            }
        }
        .padding(14).glass()
        .task { profile = try? await DiscordAPI.me(entry.token) }
    }

    private var avatar: some View {
        AsyncImage(url: profile?.avatarURL) { p in
            p.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Theme.accent
                Text(String(entry.label.prefix(1)).uppercased()).font(.headline.bold())
            }
        }
        .frame(width: 44, height: 44).clipShape(Circle())
        .overlay(Circle().stroke(Theme.crimson.opacity(0.6), lineWidth: 1.5))
    }

    private var masked: String {
        entry.token.count > 22 ? "\(entry.token.prefix(12))••••\(entry.token.suffix(6))" : entry.token
    }

    private func copy() {
        store.copy(entry)
        withAnimation { copied = true }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { withAnimation { copied = false } }
    }
}

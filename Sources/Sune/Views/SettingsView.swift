import UIKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AccountStore
    @Environment(\.dismiss) var dismiss
    @AppStorage("footerHandle") var handle = "@sune"

    var body: some View {
        NavigationStack {
            Form {
                Section("اسم الحقوق") {
                    TextField("@sune", text: $handle).autocorrectionDisabled()
                }
                Section("إدارة") {
                    Button("نسخ كل التوكنات") {
                        UIPasteboard.general.string = store.accounts.map(\.token.accessToken).joined(separator: "\n")
                    }
                    Button("تحديث كل التوكنات") { Task { await store.refreshAll() } }
                }
                Section("عن التطبيق") {
                    HStack { Text("الإصدار"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("الإعدادات")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("تم") { dismiss() } } }
        }
    }
}

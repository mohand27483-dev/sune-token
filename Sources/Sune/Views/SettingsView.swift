import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @AppStorage("handle") private var handle = "Sune"

    var body: some View {
        NavigationStack {
            Form {
                Section("الحقوق") { TextField("Sune", text: $handle) }
                Section("المظهر") {
                    HStack { Text("الأيقونة"); Spacer(); Image("logo").resizable().frame(width: 28, height: 28).clipShape(RoundedRectangle(cornerRadius: 7)) }
                }
                Section("البيانات") {
                    HStack { Text("الأقسام"); Spacer(); Text("\(store.folders.count)") }
                    HStack { Text("التوكنات"); Spacer(); Text("\(store.tokens.count)") }
                }
                Section("عن") {
                    HStack { Text("الإصدار"); Spacer(); Text("1.0.0").foregroundStyle(.secondary) }
                    HStack { Text("حقوق"); Spacer(); Text("© \(handle)") }
                }
            }
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("تم") { dismiss() } } }
        }
    }
}

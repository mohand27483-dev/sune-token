import SwiftUI
import WebKit

struct InjectView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let folderID: UUID

    @StateObject private var ex = TokenExtractor()
    @State private var mode = 0
    @State private var pasted = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    Picker("", selection: $mode) {
                        Text("حقن تلقائي").tag(0)
                        Text("لصق يدوي").tag(1)
                    }.pickerStyle(.segmented).padding()

                    if mode == 0 { webArea } else { pasteArea }
                }
            }
            .navigationTitle("إضافة توكن")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(saved ? "تم" : "حفظ") { save() }
                        .disabled(activeToken.isEmpty || saved)
                        .fontWeight(.bold)
                }
            }
            .onAppear { ex.load() }
        }
    }

    private var activeToken: String {
        mode == 0 ? (ex.token ?? "") : pasted.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var webArea: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles").foregroundStyle(Theme.ember)
                Text(ex.progress).font(.caption).foregroundStyle(.secondary)
                Spacer()
                if ex.token != nil {
                    Label("جاهز", systemImage: "checkmark.circle.fill")
                        .font(.caption.bold()).foregroundStyle(.green)
                }
            }.padding(.horizontal)

            WebContainer(web: ex.web).clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.stroke))
                .padding(.horizontal)

            Button { ex.grab() } label: {
                Label("استخراج التوكن", systemImage: "key.fill")
                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 15)
                    .background(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 16))
            }.buttonStyle(Pressable()).padding()
        }
    }

    private var pasteArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("الصق التوكن من DevTools").font(.subheadline).foregroundStyle(.secondary)
            TextEditor(text: $pasted)
                .font(.system(.caption, design: .monospaced))
                .scrollContentBackground(.hidden)
                .frame(height: 160).padding(10).glass(16)
            Text("\(pasted.count) حرف").font(.caption2).foregroundStyle(.secondary)
            Spacer()
        }.padding()
    }

    private func save() {
        Task {
            if await store.add(activeToken, to: folderID) {
                saved = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                try? await Task.sleep(nanoseconds: 500_000_000)
                dismiss()
            }
        }
    }
}

struct WebContainer: UIViewRepresentable {
    let web: WKWebView
    func makeUIView(context: Context) -> WKWebView { web }
    func updateUIView(_ ui: WKWebView, context: Context) {}
}

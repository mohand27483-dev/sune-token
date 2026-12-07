import Foundation
import SwiftUI

@MainActor
final class Store: ObservableObject {
    @Published var folders: [Folder] = []
    @Published var tokens: [TokenEntry] = []
    @Published var selected: UUID?
    @Published var busy = false
    @Published var lastError: String?

    private var url: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("sune.json")
    }

    init() {
        if let d = try? Data(contentsOf: url),
           let box = try? JSONDecoder().decode(Box.self, from: d) {
            folders = box.folders; tokens = box.tokens
        } else {
            folders = [Folder(name: "الرئيسي", icon: "star.fill")]
        }
        selected = folders.first?.id
    }

    struct Box: Codable { var folders: [Folder]; var tokens: [TokenEntry] }

    func save() {
        guard let d = try? JSONEncoder().encode(Box(folders: folders, tokens: tokens)) else { return }
        try? d.write(to: url, options: .atomic)
    }

    func addFolder(_ name: String) {
        let f = Folder(name: name.isEmpty ? "قسم" : name)
        folders.append(f); selected = f.id; save()
    }
    func deleteFolder(_ f: Folder) {
        folders.removeAll { $0.id == f.id }
        tokens.removeAll { $0.folderID == f.id }
        selected = folders.first?.id; save()
    }
    func rename(_ f: Folder, to n: String) {
        guard let i = folders.firstIndex(of: f) else { return }
        folders[i].name = n; save()
    }

    func entries(_ id: UUID?) -> [TokenEntry] {
        guard let id else { return [] }
        return tokens.filter { $0.folderID == id }.sorted { $0.addedAt > $1.addedAt }
    }

    func add(_ token: String, to folderID: UUID) async -> Bool {
        busy = true; defer { busy = false }
        let t = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { lastError = "التوكن فاضي"; return false }
        guard !tokens.contains(where: { $0.token == t }) else { lastError = "التوكن مضاف مسبقًا"; return false }
        let user = (try? await DiscordAPI.me(t))?.display ?? "حساب"
        tokens.insert(TokenEntry(folderID: folderID, label: user, username: user, token: t), at: 0)
        save(); return true
    }

    func delete(_ e: TokenEntry) { tokens.removeAll { $0.id == e.id }; save() }
    func copy(_ e: TokenEntry) { UIPasteboard.general.string = e.token }
    func copyAll(_ id: UUID?) { UIPasteboard.general.string = entries(id).map(\.token).joined(separator: "\n") }
}

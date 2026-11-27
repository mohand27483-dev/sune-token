import Foundation

struct Account: Codable, Identifiable {
    var id: String { user.id }
    var user: DiscordUser
    var token: TokenPair
    var addedAt: Date
}

@MainActor
final class AccountStore: ObservableObject {
    @Published var accounts: [Account] = []
    @Published var busy = false
    private let url: URL = {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return d.appendingPathComponent("accounts.json")
    }()

    init() { load() }

    func load() {
        guard let d = try? Data(contentsOf: url) else { return }
        accounts = (try? JSONDecoder().decode([Account].self, from: d)) ?? []
    }

    func save() { if let d = try? JSONEncoder().encode(accounts) { try? d.write(to: url, options: .atomic) } }

    func add() async {
        busy = true; defer { busy = false }
        do {
            let (user, pair) = try await DiscordAuth.shared.login()
            accounts.removeAll { $0.id == user.id }
            accounts.insert(Account(user: user, token: pair, addedAt: Date()), at: 0)
            save()
        } catch { print("login failed: \(error)") }
    }

    func refreshAll() async {
        busy = true; defer { busy = false }
        for i in accounts.indices where accounts[i].token.expired {
            if let p = try? await DiscordAuth.shared.refresh(accounts[i].token) { accounts[i].token = p }
        }
        save()
    }

    func delete(_ a: Account) { accounts.removeAll { $0.id == a.id }; save() }
}

import Foundation

enum DiscordAPI {
    static func me(_ token: String) async throws -> DiscordProfile {
        var req = URLRequest(url: URL(string: "https://discord.com/api/v10/users/@me")!)
        req.setValue(token, forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 15
        let (data, res) = try await URLSession.shared.data(for: req)
        guard (res as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.userAuthenticationRequired) }
        return try JSONDecoder().decode(DiscordProfile.self, from: data)
    }
}

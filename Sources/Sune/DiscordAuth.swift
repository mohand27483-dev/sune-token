import Foundation
import AuthenticationServices
import CryptoKit
import Security

enum AuthError: Error { case badState, noCode, network }

struct DiscordUser: Codable, Identifiable {
    let id: String; let username: String; let discriminator: String?
    let global_name: String?; let avatar: String?
    var display: String { global_name ?? username }
    var avatarURL: URL? {
        guard let avatar else { return nil }
        return URL(string: "https://cdn.discordapp.com/avatars/\(id)/\(avatar).png?size=256")
    }
}

struct TokenPair: Codable {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date
    var expired: Bool { expiresAt < Date().addingTimeInterval(60) }
}

final class DiscordAuth: NSObject, ASWebAuthenticationPresentationContextProviding {
    static let shared = DiscordAuth()
    static let clientID = "1575832875301994621"   // â† Ø­Ø· Ø§Ù„Ø¢ÙŠ Ø¯ÙŠ
    static let redirect = "sune://callback"
    static let scopes = "identify guilds connections email"

    func presentationAnchor(for s: ASWebAuthenticationSession) -> ASPresentationAnchor {
        ASPresentationAnchor()
    }

    private func pkce() -> (String, String) {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let verifier = Data(bytes).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        let hash = SHA256.hash(data: Data(verifier.utf8))
        let challenge = Data(hash).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return (verifier, challenge)
    }

    func login() async throws -> (DiscordUser, TokenPair) {
        let (verifier, challenge) = pkce()
        let state = UUID().uuidString
        var c = URLComponents(string: "https://discord.com/api/oauth2/authorize")!
        c.queryItems = [
            .init(name: "client_id", value: Self.clientID),
            .init(name: "response_type", value: "code"),
            .init(name: "redirect_uri", value: Self.redirect),
            .init(name: "scope", value: Self.scopes),
            .init(name: "code_challenge", value: challenge),
            .init(name: "code_challenge_method", value: "S256"),
            .init(name: "state", value: state),
            .init(name: "prompt", value: "consent")
        ]
        let code: String = try await withCheckedThrowingContinuation { cont in
            let session = ASWebAuthenticationSession(url: c.url!, callbackURLScheme: "sune") { url, err in
                if let err { return cont.resume(throwing: err) }
                guard let url, let comp = URLComponents(url: url, resolvingAgainstBaseURL: false),
                      comp.queryItems?.first(where: { $0.name == "state" })?.value == state,
                      let code = comp.queryItems?.first(where: { $0.name == "code" })?.value
                else { return cont.resume(throwing: AuthError.badState) }
                cont.resume(returning: code)
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = true
            session.start()
        }
        return try await exchange(code: code, verifier: verifier)
    }

    private func exchange(code: String, verifier: String) async throws -> (DiscordUser, TokenPair) {
        var req = URLRequest(url: URL(string: "https://discord.com/api/oauth2/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let body = [
            "client_id=\(Self.clientID)",
            "grant_type=authorization_code",
            "code=\(code)",
            "redirect_uri=\(Self.redirect.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!)",
            "code_verifier=\(verifier)"
        ].joined(separator: "&")
        req.httpBody = body.data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: req)
        struct Tok: Decodable { let access_token: String; let refresh_token: String?; let expires_in: Int }
        let t = try JSONDecoder().decode(Tok.self, from: data)
        let pair = TokenPair(accessToken: t.access_token, refreshToken: t.refresh_token,
                             expiresAt: Date().addingTimeInterval(TimeInterval(t.expires_in)))
        return (try await me(token: pair.accessToken), pair)
    }

    func me(token: String) async throws -> DiscordUser {
        var req = URLRequest(url: URL(string: "https://discord.com/api/v10/users/@me")!)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(DiscordUser.self, from: data)
    }

    func refresh(_ pair: TokenPair) async throws -> TokenPair {
        guard let rt = pair.refreshToken else { throw AuthError.network }
        var req = URLRequest(url: URL(string: "https://discord.com/api/oauth2/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        req.httpBody = "client_id=\(Self.clientID)&grant_type=refresh_token&refresh_token=\(rt)".data(using: .utf8)
        let (data, _) = try await URLSession.shared.data(for: req)
        struct Tok: Decodable { let access_token: String; let refresh_token: String?; let expires_in: Int }
        let t = try JSONDecoder().decode(Tok.self, from: data)
        return TokenPair(accessToken: t.access_token, refreshToken: t.refresh_token,
                         expiresAt: Date().addingTimeInterval(TimeInterval(t.expires_in)))
    }
}


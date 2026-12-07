import Foundation

struct Folder: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var icon = "folder.fill"
    var createdAt = Date()
}

struct TokenEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    var folderID: UUID
    var label: String
    var username: String
    var token: String
    var addedAt = Date()
}

struct DiscordProfile: Codable {
    var id: String; var username: String; var global_name: String?
    var discriminator: String?; var avatar: String?
    var display: String { global_name ?? username }
    var avatarURL: URL? {
        guard let avatar else { return nil }
        return URL(string: "https://cdn.discordapp.com/avatars/\(id)/\(avatar).png?size=256")
    }
}

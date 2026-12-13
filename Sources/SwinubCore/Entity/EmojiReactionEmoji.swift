import Foundation

/// Fedibird extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/emoji_reaction_emoji_serializer.rb
public struct EmojiReactionEmoji: Codable, Equatable, Hashable, Sendable {
    public let name: String
    public let domain: String?
    public let custom: Bool
    public let count: Int
    public let lastUsedAt: Date?
    public let url: URL?
    public let staticURL: URL?
    public let width: Int?
    public let height: Int?
    public let thumbhash: String?
    public let alternateName: String?
    public let ruby: String?
    public let aliases: [String]?

    enum CodingKeys: String, CodingKey {
        case name
        case domain
        case custom
        case count
        case lastUsedAt 
        case url
        case staticURL = "staticUrl"
        case width
        case height
        case thumbhash
        case alternateName 
        case ruby
        case aliases
    }
}

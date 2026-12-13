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

extension EmojiReactionEmoji {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.domain = try container.decodeIfPresent(String.self, forKey: .domain)
        self.custom = try container.decode(Bool.self, forKey: .custom)
        self.count = try container.decode(Int.self, forKey: .count)
        self.lastUsedAt = try container.decodeIfPresent(Date.self, forKey: .lastUsedAt)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticURL = try container.decodeLenientURLIfPresent(forKey: .staticURL)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
        self.thumbhash = try container.decodeIfPresent(String.self, forKey: .thumbhash)
        self.alternateName = try container.decodeIfPresent(String.self, forKey: .alternateName)
        self.ruby = try container.decodeIfPresent(String.self, forKey: .ruby)
        self.aliases = try container.decodeIfPresent([String].self, forKey: .aliases)
    }
}

import Foundation

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://docs.joinmastodon.org/entities/Reaction/
public struct EmojiReaction: Codable, Sendable {
    public let name: String
    public let count: Int
    public let accountIds: [Account.ID]?
    public let me: Bool

    // ondemand resource emoji
    public let url: URL?
    public let staticUrl: URL?
    public let domain: String?
    public let width: Int?
    public let height: Int?
}

extension EmojiReaction {
    private enum DecodingKeys: String, CodingKey {
        case name, count, accountIds, me, url, staticUrl, domain, width, height
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.count = try container.decode(Int.self, forKey: .count)
        self.accountIds = try container.decodeIfPresent([Account.ID].self, forKey: .accountIds)
        self.me = try container.decode(Bool.self, forKey: .me)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticUrl = try container.decodeLenientURLIfPresent(forKey: .staticUrl)
        self.domain = try container.decodeIfPresent(String.self, forKey: .domain)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
    }
}

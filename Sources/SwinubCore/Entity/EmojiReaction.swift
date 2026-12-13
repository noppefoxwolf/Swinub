import Foundation

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://docs.joinmastodon.org/entities/Reaction/
public struct EmojiReaction: Codable, Sendable {
    public let name: String
    public let count: Int
    public let accountIDs: [Account.ID]?
    public let me: Bool

    // ondemand resource emoji
    public let url: URL?
    public let staticURL: URL?
    public let domain: String?
    public let width: Int?
    public let height: Int?
}

extension EmojiReaction {
    private enum DecodingKeys: String, CodingKey {
        case name, count, accountIDs = "accountIds", me, url, staticURL = "staticUrl", domain, width, height
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.count = try container.decode(Int.self, forKey: .count)
        self.accountIDs = try container.decodeIfPresent([Account.ID].self, forKey: .accountIDs)
        self.me = try container.decode(Bool.self, forKey: .me)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticURL = try container.decodeLenientURLIfPresent(forKey: .staticURL)
        self.domain = try container.decodeIfPresent(String.self, forKey: .domain)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
    }
}

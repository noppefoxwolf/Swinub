import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/リアクションデッキAPI
public struct ReactionDeckEmoji: Codable, Equatable, Hashable, Sendable {
    public let name: String
    public let url: URL?
    public let staticUrl: URL?
    public let width: Int?
    public let height: Int?

    enum CodingKeys: String, CodingKey {
        case name
        case url
        case staticUrl
        case width
        case height
    }
}

extension ReactionDeckEmoji {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticUrl = try container.decodeLenientURLIfPresent(forKey: .staticUrl)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
    }
}

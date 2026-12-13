import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Tag/
public struct Tag: Codable, Sendable {
    public let name: String
    public var url: URL?
    public let history: [TagHistory]
    public let following: Bool?
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Tag/
public struct TagHistory: Codable, Sendable {
    // UNIX timestamp
    public let day: String
    public let accounts: String
    public let uses: String
}

extension Tag {
    private enum DecodingKeys: String, CodingKey {
        case name, url, history, following
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.history = try container.decode([TagHistory].self, forKey: .history)
        self.following = try container.decodeIfPresent(Bool.self, forKey: .following)
    }
}

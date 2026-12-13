import Foundation

// Firefish extension.
/// - SeeAlso: https://docs.joinmastodon.org/entities/Reaction/
public struct Reaction: Sendable, Codable {
    public let count: Int
    public let me: Bool
    public let name: String
    public let url: URL?
    public let staticURL: URL?
}

extension Reaction {
    private enum DecodingKeys: String, CodingKey {
        case count, me, name, url, staticURL = "staticUrl"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.count = try container.decode(Int.self, forKey: .count)
        self.me = try container.decode(Bool.self, forKey: .me)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticURL = try container.decodeLenientURLIfPresent(forKey: .staticURL)
    }
}

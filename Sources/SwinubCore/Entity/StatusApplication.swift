import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Application/
public struct StatusApplication: Codable, Sendable {
    public let name: String
    public let website: URL?
}

extension StatusApplication {
    private enum DecodingKeys: String, CodingKey {
        case name, website
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.website = try container.decodeLenientURLIfPresent(forKey: .website)
    }
}

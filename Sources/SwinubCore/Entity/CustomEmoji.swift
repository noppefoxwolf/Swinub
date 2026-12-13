import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/CustomEmoji/
public struct CustomEmoji: Codable, Sendable {
    public let shortcode: String

    public let url: URL?

    public let staticUrl: URL?

    public let visibleInPicker: Bool
    public let category: String?

    // fedibird extensions
    public let width: Int?
    public let height: Int?
    public let aliases: [String]?
}

extension CustomEmoji {
    private enum DecodingKeys: String, CodingKey {
        case shortcode, url, staticUrl, visibleInPicker, category, width, height, aliases
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.shortcode = try container.decode(String.self, forKey: .shortcode)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.staticUrl = try container.decodeLenientURLIfPresent(forKey: .staticUrl)
        self.visibleInPicker = try container.decode(Bool.self, forKey: .visibleInPicker)
        self.category = try container.decodeIfPresent(String.self, forKey: .category)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
        self.aliases = try container.decodeIfPresent([String].self, forKey: .aliases)
    }
}

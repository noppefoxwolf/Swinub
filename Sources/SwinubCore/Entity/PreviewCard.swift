import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/PreviewCard/
public struct PreviewCard: Codable, Sendable {
    public var url: URL?
    public let title: String
    public let description: String
    public let type: PreviewCardType
    public let authorName: String
    public let authorUrl: String
    public let providerName: String
    public let providerUrl: String
    public let html: String
    public let width: Int
    public let height: Int
    public var image: URL?
    public let embedUrl: String
    public let blurhash: String?
}

extension PreviewCard {
    private enum DecodingKeys: String, CodingKey {
        case url, title, description, type, authorName, authorUrl, providerName, providerUrl, html, width, height, image, embedUrl, blurhash
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decode(String.self, forKey: .description)
        self.type = try container.decode(PreviewCardType.self, forKey: .type)
        self.authorName = try container.decode(String.self, forKey: .authorName)
        self.authorUrl = try container.decode(String.self, forKey: .authorUrl)
        self.providerName = try container.decode(String.self, forKey: .providerName)
        self.providerUrl = try container.decode(String.self, forKey: .providerUrl)
        self.html = try container.decode(String.self, forKey: .html)
        self.width = try container.decode(Int.self, forKey: .width)
        self.height = try container.decode(Int.self, forKey: .height)
        self.image = try container.decodeLenientURLIfPresent(forKey: .image)
        self.embedUrl = try container.decode(String.self, forKey: .embedUrl)
        self.blurhash = try container.decodeIfPresent(String.self, forKey: .blurhash)
    }
}

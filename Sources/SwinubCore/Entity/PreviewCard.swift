import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/PreviewCard/
public struct PreviewCard: Codable, Sendable {
    public var url: URL?
    public let title: String
    public let description: String
    public let type: PreviewCardType
    public let authorName: String
    public let authorURL: String
    public let providerName: String
    public let providerURL: String
    public let html: String
    public let width: Int
    public let height: Int
    public var image: URL?
    public let embedURL: String
    public let blurhash: String?
}

extension PreviewCard {
    private enum DecodingKeys: String, CodingKey {
        case url, title, description, type, authorName, authorURL = "authorUrl", providerName, providerURL = "providerUrl", html, width, height, image, embedURL = "embedUrl", blurhash
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decode(String.self, forKey: .description)
        self.type = try container.decode(PreviewCardType.self, forKey: .type)
        self.authorName = try container.decode(String.self, forKey: .authorName)
        self.authorURL = try container.decode(String.self, forKey: .authorURL)
        self.providerName = try container.decode(String.self, forKey: .providerName)
        self.providerURL = try container.decode(String.self, forKey: .providerURL)
        self.html = try container.decode(String.self, forKey: .html)
        self.width = try container.decode(Int.self, forKey: .width)
        self.height = try container.decode(Int.self, forKey: .height)
        self.image = try container.decodeLenientURLIfPresent(forKey: .image)
        self.embedURL = try container.decode(String.self, forKey: .embedURL)
        self.blurhash = try container.decodeIfPresent(String.self, forKey: .blurhash)
    }
}

import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/PreviewCard/
public struct TrendsLink: Codable, Sendable {
    public let url: URL
    public let title: String
    public let description: String
    public let type: String
    public let authorName: String?
    public let authorUrl: String?
    public let providerName: String?
    public let providerUrl: String?
    public let html: String?
    public let width: Int?
    public let height: Int?
    public let image: URL?
    public let embedUrl: String?
    public let blurhash: String?
    public let history: [TrendsLinkHistory]
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/PreviewCard/
public struct TrendsLinkHistory: Codable, Sendable {
    /// UNIX timestamp
    public let day: String
    public let accounts: String
    public let uses: String
}

extension TrendsLink {
    private enum DecodingKeys: String, CodingKey {
        case url, title, description, type, authorName, authorUrl, providerName, providerUrl, html, width, height, image, embedUrl, blurhash, history
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.url = try container.decode(URL.self, forKey: .url)
        self.title = try container.decode(String.self, forKey: .title)
        self.description = try container.decode(String.self, forKey: .description)
        self.type = try container.decode(String.self, forKey: .type)
        self.authorName = try container.decodeIfPresent(String.self, forKey: .authorName)
        self.authorUrl = try container.decodeIfPresent(String.self, forKey: .authorUrl)
        self.providerName = try container.decodeIfPresent(String.self, forKey: .providerName)
        self.providerUrl = try container.decodeIfPresent(String.self, forKey: .providerUrl)
        self.html = try container.decodeIfPresent(String.self, forKey: .html)
        self.width = try container.decodeIfPresent(Int.self, forKey: .width)
        self.height = try container.decodeIfPresent(Int.self, forKey: .height)
        self.image = try container.decodeLenientURLIfPresent(forKey: .image)
        self.embedUrl = try container.decodeIfPresent(String.self, forKey: .embedUrl)
        self.blurhash = try container.decodeIfPresent(String.self, forKey: .blurhash)
        self.history = try container.decode([TrendsLinkHistory].self, forKey: .history)
    }
}

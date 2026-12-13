import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/MediaAttachment/
public struct MediaAttachment: Codable, Identifiable, Sendable {
    public let id: ID
    public let type: MediaAttachmentType

    public var url: URL?
    public var previewURL: URL?
    public let remoteURL: URL?
    public let description: String?
    public let blurhash: String?
    // Fedibird may send a null meta for posts originating from Misskey.
    public let meta: Meta?

    public struct Meta: Codable, Sendable {

        public let original: MetaItem?
        public let small: MetaItem?
        public let tiny: MetaItem?

        public struct MetaItem: Codable, Sendable {
            public let width: Int?
            public let height: Int?
            public let size: String?
            public let aspect: Double?
        }
    }

    public struct ID: Equatable, Hashable, Sendable, Codable, CustomStringConvertible {
        public let rawValue: String
        public var description: String { rawValue }

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            self.rawValue = try container.decode(String.self)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
}

extension MediaAttachment {
    private enum DecodingKeys: String, CodingKey {
        case id, type, url, previewURL = "previewUrl", remoteURL = "remoteUrl", description, blurhash, meta
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(ID.self, forKey: .id)
        self.type = try container.decode(MediaAttachmentType.self, forKey: .type)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.previewURL = try container.decodeLenientURLIfPresent(forKey: .previewURL)
        self.remoteURL = try container.decodeLenientURLIfPresent(forKey: .remoteURL)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.blurhash = try container.decodeIfPresent(String.self, forKey: .blurhash)
        self.meta = try container.decodeIfPresent(Meta.self, forKey: .meta)
    }
}

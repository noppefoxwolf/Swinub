import Foundation

/// Fedibird extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/favourite_domain_serializer.rb
public struct FavouriteDomain: Codable, Identifiable, Equatable, Hashable, Sendable {
    public init(
        id: ID,
        name: String,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.updatedAt = updatedAt
    }

    public let id: ID
    public let name: String
    public let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case updatedAt 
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

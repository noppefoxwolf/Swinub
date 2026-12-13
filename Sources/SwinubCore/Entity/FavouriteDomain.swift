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

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

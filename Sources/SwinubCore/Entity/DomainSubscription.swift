import Foundation

// https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/domain_subscribe_serializer.rb
public struct DomainSubscription: Codable, Identifiable, Equatable, Hashable, Sendable {
    public init(
        id: ID,
        listID: List.ID? = nil,
        domain: String,
        updatedAt: Date
    ) {
        self.id = id
        self.listID = listID
        self.domain = domain
        self.updatedAt = updatedAt
    }

    public let id: ID
    public let listID: List.ID?
    public let domain: String
    public let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case listID = "listId"
        case domain
        case updatedAt
    }

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

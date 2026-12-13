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

import Foundation

// https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/domain_subscribe_serializer.rb
public struct DomainSubscribe: Codable, Identifiable, Equatable, Hashable, Sendable {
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

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(ID.self, forKey: .id)
        if let stringValue = try? container.decodeIfPresent(String.self, forKey: .listID) {
            self.listID = List.ID(rawValue: stringValue)
        } else if let intValue = try? container.decodeIfPresent(Int64.self, forKey: .listID) {
            self.listID = List.ID(rawValue: String(intValue))
        } else {
            self.listID = nil
        }
        self.domain = try container.decode(String.self, forKey: .domain)
        self.updatedAt = try container.decode(Date.self, forKey: .updatedAt)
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

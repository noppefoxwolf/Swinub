import Foundation

extension Notification {
    public struct RelationshipSeveranceEvent: Codable, Identifiable, Sendable {
        public let id: String
        public let type: String
        public let purged: Bool
        public let targetName: String
        public let followersCount: Int
        public let followingCount: Int
        public let createdAt: Date
    }

    public struct ModerationWarning: Codable, Identifiable, Sendable {
        public let id: String
        public let action: String
        public let text: String
        public let statusIDs: [Status.ID]?
        public let createdAt: Date
        public let targetAccount: Account?
        public let appeal: Appeal?

        enum CodingKeys: String, CodingKey {
            case id, action, text
            case statusIDs = "statusIds"
            case createdAt, targetAccount, appeal
        }

        public struct Appeal: Codable, Sendable {
            public let text: String
            public let state: String
        }
    }

    public struct Collection: Codable, Identifiable, Sendable {
        public let id: String
        public let uri: URL
        public let name: String
        public let description: String?
        public let language: String?
        public let accountID: Account.ID
        public let local: Bool
        public let sensitive: Bool
        public let discoverable: Bool
        public let url: URL?
        public let itemCount: Int
        public let createdAt: Date
        public let updatedAt: Date
        public let tag: Tag?
        public let items: [Item]

        public struct Tag: Codable, Sendable {
            public let name: String
            public let url: URL
        }

        public struct Item: Codable, Identifiable, Sendable {
            public let id: String
            public let state: String
            public let createdAt: Date
            public let accountID: Account.ID?

            enum CodingKeys: String, CodingKey {
                case id, state, createdAt
                case accountID = "accountId"
            }
        }
    }

    /// The server may include HTML in these display strings.
    public struct Fallback: Codable, Sendable {
        public let title: String
        public let summary: String?
        public let description: String?
    }
}

extension Notification.Collection {
    private enum DecodingKeys: String, CodingKey {
        case id, uri, name, description, language, accountID = "accountId", local, sensitive, discoverable, url, itemCount, createdAt, updatedAt, tag, items
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.uri = try container.decode(URL.self, forKey: .uri)
        self.name = try container.decode(String.self, forKey: .name)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.accountID = try container.decode(Account.ID.self, forKey: .accountID)
        self.local = try container.decode(Bool.self, forKey: .local)
        self.sensitive = try container.decode(Bool.self, forKey: .sensitive)
        self.discoverable = try container.decode(Bool.self, forKey: .discoverable)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.itemCount = try container.decode(Int.self, forKey: .itemCount)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        self.tag = try container.decodeIfPresent(Tag.self, forKey: .tag)
        self.items = try container.decode([Item].self, forKey: .items)
    }
}

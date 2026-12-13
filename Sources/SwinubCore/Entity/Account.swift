import Foundation

// https://docs.joinmastodon.org/entities/Account/#avatar
public struct Account: Codable, Identifiable, Sendable {
    public let id: ID
    public let username: String
    public let acct: String
    public var url: URL?
    public let displayName: String
    public let note: String
    public var avatar: URL?
    public var header: URL?
    public let fields: [AccountField]
    public let emojis: [CustomEmoji]
    public let createdAt: Date
    /// ISO 8601 date string as returned by the server.
    ///
    /// This stays a `String` rather than a `Date` because Mastodon returns a
    /// date only (for example `"2024-09-06"`) here, not a date-time;
    /// converting it would invent a time of day the server did not provide.
    public let lastStatusAt: String?
    public let statusesCount: Int
    public let followersCount: Int
    public let followingCount: Int
    public let subscribingCount: Int?
    
    public let hideCollections: Bool?
    // fedibirds
    public let otherSettings: OtherSettings?

    // Sharkey instances such as ddoskey.com can return null for bot in notification accounts.
    public let bot: Bool?
    public let locked: Bool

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

    public struct OtherSettings: Codable, Sendable {
        public let hideNetwork: Bool?
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Account/
public struct AccountField: Codable, Sendable {
    public let name: String
    public let value: String
    public let verifiedAt: Date?
}

extension Account {
    private enum DecodingKeys: String, CodingKey {
        case id, username, acct, url, displayName, note, avatar, header, fields, emojis, createdAt, lastStatusAt, statusesCount, followersCount, followingCount, subscribingCount, hideCollections, otherSettings, bot, locked
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(ID.self, forKey: .id)
        self.username = try container.decode(String.self, forKey: .username)
        self.acct = try container.decode(String.self, forKey: .acct)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.displayName = try container.decode(String.self, forKey: .displayName)
        self.note = try container.decode(String.self, forKey: .note)
        self.avatar = try container.decodeLenientURLIfPresent(forKey: .avatar)
        self.header = try container.decodeLenientURLIfPresent(forKey: .header)
        self.fields = try container.decode([AccountField].self, forKey: .fields)
        self.emojis = try container.decode([CustomEmoji].self, forKey: .emojis)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.lastStatusAt = try container.decodeIfPresent(String.self, forKey: .lastStatusAt)
        self.statusesCount = try container.decode(Int.self, forKey: .statusesCount)
        self.followersCount = try container.decode(Int.self, forKey: .followersCount)
        self.followingCount = try container.decode(Int.self, forKey: .followingCount)
        self.subscribingCount = try container.decodeIfPresent(Int.self, forKey: .subscribingCount)
        self.hideCollections = try container.decodeIfPresent(Bool.self, forKey: .hideCollections)
        self.otherSettings = try container.decodeIfPresent(OtherSettings.self, forKey: .otherSettings)
        self.bot = try container.decodeIfPresent(Bool.self, forKey: .bot)
        self.locked = try container.decode(Bool.self, forKey: .locked)
    }
}

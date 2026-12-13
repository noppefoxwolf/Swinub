import Foundation

// Response model for /api/v1/accounts/verify_credentials
/// - SeeAlso: https://docs.joinmastodon.org/entities/Account/
public struct VerifyCredentialsAccount: Codable, Identifiable, Sendable {
    public let id: Account.ID
    public let username: String
    public let acct: String
    public var url: URL?
    public let displayName: String
    public let locked: Bool
    public let bot: Bool
    public let discoverable: Bool?
    public let group: Bool?
    public let createdAt: Date
    public let note: String

    public var avatar: URL?
    public var avatarStatic: URL?
    public var header: URL?
    public var headerStatic: URL?

    public let followersCount: Int
    public let followingCount: Int
    public let statusesCount: Int
    /// ISO 8601 date string as returned by the server.
    ///
    /// This stays a `String` rather than a `Date` because Mastodon returns a
    /// date only (for example `"2024-09-06"`) here, not a date-time;
    /// converting it would invent a time of day the server did not provide.
    public let lastStatusAt: String?
    public let noindex: Bool?

    public let source: Source?
    public let emojis: [CustomEmoji]
    public let roles: [Role]?
    public let fields: [AccountField]
    public let role: Role?

    public struct Source: Codable, Sendable {
        public let privacy: String?
        public let sensitive: Bool?
        public let language: String?
        public let note: String?
        public let fields: [AccountField]?
        public let followRequestsCount: Int?
    }

    public struct Role: Codable, Sendable {
        public let id: String
        public let name: String
        public let permissions: String?
        public let color: String?
        public let highlighted: Bool?
    }
}


extension VerifyCredentialsAccount {
    private enum DecodingKeys: String, CodingKey {
        case id, username, acct, url, displayName, locked, bot, discoverable, group, createdAt, note, avatar, avatarStatic, header, headerStatic, followersCount, followingCount, statusesCount, lastStatusAt, noindex, source, emojis, roles, fields, role
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(Account.ID.self, forKey: .id)
        self.username = try container.decode(String.self, forKey: .username)
        self.acct = try container.decode(String.self, forKey: .acct)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.displayName = try container.decode(String.self, forKey: .displayName)
        self.locked = try container.decode(Bool.self, forKey: .locked)
        self.bot = try container.decode(Bool.self, forKey: .bot)
        self.discoverable = try container.decodeIfPresent(Bool.self, forKey: .discoverable)
        self.group = try container.decodeIfPresent(Bool.self, forKey: .group)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.note = try container.decode(String.self, forKey: .note)
        self.avatar = try container.decodeLenientURLIfPresent(forKey: .avatar)
        self.avatarStatic = try container.decodeLenientURLIfPresent(forKey: .avatarStatic)
        self.header = try container.decodeLenientURLIfPresent(forKey: .header)
        self.headerStatic = try container.decodeLenientURLIfPresent(forKey: .headerStatic)
        self.followersCount = try container.decode(Int.self, forKey: .followersCount)
        self.followingCount = try container.decode(Int.self, forKey: .followingCount)
        self.statusesCount = try container.decode(Int.self, forKey: .statusesCount)
        self.lastStatusAt = try container.decodeIfPresent(String.self, forKey: .lastStatusAt)
        self.noindex = try container.decodeIfPresent(Bool.self, forKey: .noindex)
        self.source = try container.decodeIfPresent(Source.self, forKey: .source)
        self.emojis = try container.decode([CustomEmoji].self, forKey: .emojis)
        self.roles = try container.decodeIfPresent([Role].self, forKey: .roles)
        self.fields = try container.decode([AccountField].self, forKey: .fields)
        self.role = try container.decodeIfPresent(Role.self, forKey: .role)
    }
}

import Foundation

//https://docs.joinmastodon.org/entities/Status/#content
public struct Status: Codable, Identifiable, Sendable {
    public let id: ID
    public let createdAt: Date
    public let editedAt: Date?
    public let account: Account
    public let content: String
    public let url: URL?
    public let inReplyToID: Status.ID?
    public let inReplyToAccountID: Account.ID?
    public let visibility: StatusVisibility
    
    // API Version 7
    public let quoteApproval: QuoteApproval?

    // kmy.blue
    // https://github.com/kmycode/mastodon/wiki/ローカル公開API#既存のオブジェクトに追加されたプロパティ
    public let visibilityEx: StatusVisibility?
    public let sensitive: Bool
    public let spoilerText: String
    public let language: String?
    public let reblog: Boxed<Status>?
    // fedibird
    public let quote: Quote?
    public let poll: Poll?
    public let card: PreviewCard?
    public let mediaAttachments: [MediaAttachment]
    public let mentions: [Mention]
    public let application: StatusApplication?
    public let tags: [Status.Tag]
    public let emojis: [CustomEmoji]
    public let reblogsCount: Int
    public let favouritesCount: Int
    public let repliesCount: Int

    public let favourited: Bool?
    public let reblogged: Bool?
    public let muted: Bool?
    public let bookmarked: Bool?
    public let pinned: Bool?

    public let filtered: [FilterResult]?

    // fedibird, kmy.blue extensions
    public let emojiReactions: [EmojiReaction]?

    // Firefish extensions
    public let reactions: [Reaction]?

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


extension Status {
    public struct Tag: Codable, Sendable {
        public let name: String
        public let url: URL?
    }
}

extension Status {
    public struct Mention: Identifiable, Codable, Sendable {
        public let id: ID
        public let username: String
        public let url: URL?
        public let acct: String

        public struct ID: Equatable, Hashable, Sendable, Codable, CustomStringConvertible {
            public let rawValue: String
            public var description: String { rawValue }

            public init(from decoder: any Decoder) throws {
                let container = try decoder.singleValueContainer()
                self.rawValue = try container.decode(String.self)
            }
        }
    }
}

extension Status {
    private enum DecodingKeys: String, CodingKey {
        case id, createdAt, editedAt, account, content, url, inReplyToID = "inReplyToId", inReplyToAccountID = "inReplyToAccountId", visibility, quoteApproval, visibilityEx, sensitive, spoilerText, language, reblog, quote, poll, card, mediaAttachments, mentions, application, tags, emojis, reblogsCount, favouritesCount, repliesCount, favourited, reblogged, muted, bookmarked, pinned, filtered, emojiReactions, reactions
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(ID.self, forKey: .id)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.editedAt = try container.decodeIfPresent(Date.self, forKey: .editedAt)
        self.account = try container.decode(Account.self, forKey: .account)
        self.content = try container.decode(String.self, forKey: .content)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.inReplyToID = try container.decodeIfPresent(Status.ID.self, forKey: .inReplyToID)
        self.inReplyToAccountID = try container.decodeIfPresent(Account.ID.self, forKey: .inReplyToAccountID)
        self.visibility = try container.decode(StatusVisibility.self, forKey: .visibility)
        self.quoteApproval = try container.decodeIfPresent(QuoteApproval.self, forKey: .quoteApproval)
        self.visibilityEx = try container.decodeIfPresent(StatusVisibility.self, forKey: .visibilityEx)
        self.sensitive = try container.decode(Bool.self, forKey: .sensitive)
        self.spoilerText = try container.decode(String.self, forKey: .spoilerText)
        self.language = try container.decodeIfPresent(String.self, forKey: .language)
        self.reblog = try container.decodeIfPresent(Boxed<Status>.self, forKey: .reblog)
        self.quote = try container.decodeIfPresent(Quote.self, forKey: .quote)
        self.poll = try container.decodeIfPresent(Poll.self, forKey: .poll)
        self.card = try container.decodeIfPresent(PreviewCard.self, forKey: .card)
        self.mediaAttachments = try container.decode([MediaAttachment].self, forKey: .mediaAttachments)
        self.mentions = try container.decode([Mention].self, forKey: .mentions)
        self.application = try container.decodeIfPresent(StatusApplication.self, forKey: .application)
        self.tags = try container.decode([Tag].self, forKey: .tags)
        self.emojis = try container.decode([CustomEmoji].self, forKey: .emojis)
        self.reblogsCount = try container.decode(Int.self, forKey: .reblogsCount)
        self.favouritesCount = try container.decode(Int.self, forKey: .favouritesCount)
        self.repliesCount = try container.decode(Int.self, forKey: .repliesCount)
        self.favourited = try container.decodeIfPresent(Bool.self, forKey: .favourited)
        self.reblogged = try container.decodeIfPresent(Bool.self, forKey: .reblogged)
        self.muted = try container.decodeIfPresent(Bool.self, forKey: .muted)
        self.bookmarked = try container.decodeIfPresent(Bool.self, forKey: .bookmarked)
        self.pinned = try container.decodeIfPresent(Bool.self, forKey: .pinned)
        self.filtered = try container.decodeIfPresent([FilterResult].self, forKey: .filtered)
        self.emojiReactions = try container.decodeLenientEmojiReactionsIfPresent(forKey: .emojiReactions)
        self.reactions = try container.decodeIfPresent([Reaction].self, forKey: .reactions)
    }
}

extension Status.Tag {
    private enum DecodingKeys: String, CodingKey {
        case name, url
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
    }
}

extension Status.Mention {
    private enum DecodingKeys: String, CodingKey {
        case id, username, url, acct
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.id = try container.decode(ID.self, forKey: .id)
        self.username = try container.decode(String.self, forKey: .username)
        self.url = try container.decodeLenientURLIfPresent(forKey: .url)
        self.acct = try container.decode(String.self, forKey: .acct)
    }
}

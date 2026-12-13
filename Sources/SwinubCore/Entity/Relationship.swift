// https://docs.joinmastodon.org/entities/Relationship/
public struct Relationship: Codable, Identifiable, Sendable {
    public let id: ID
    public let following: Bool
    public let showingReblogs: Bool
    public let notifying: Bool
    public let followedBy: Bool
    public let blocking: Bool
    public let blockedBy: Bool
    public let muting: Bool
    public let requested: Bool
    public let endorsed: Bool?
    public let note: String?
    public let accountSubscribing: [String: AccountSubscription]?

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }

    public struct AccountSubscription: Codable, Sendable {
        public let reblogs: Bool?
        public let mediaOnly: Bool?

        public init(reblogs: Bool? = nil, mediaOnly: Bool? = nil) {
            self.reblogs = reblogs
            self.mediaOnly = mediaOnly
        }
    }
}

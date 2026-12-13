/// - SeeAlso: https://docs.joinmastodon.org/entities/Conversation/
public struct Conversation: Codable, Sendable {
    public let id: ID
    public let unread: Bool
    public let accounts: [Account]
    public let lastStatus: Status?

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

// https://docs.joinmastodon.org/entities/Announcement/#id
public struct Announcement: Codable, Identifiable, Sendable {
    public let id: ID
    public let content: String

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

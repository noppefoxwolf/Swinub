/// - SeeAlso: https://docs.joinmastodon.org/entities/FilterKeyword/
public struct FilterKeyword: Codable, Hashable, Sendable {
    public let id: ID
    public let keyword: String
    public let wholeWord: Bool

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

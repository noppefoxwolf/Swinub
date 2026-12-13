import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct Antenna: Codable, Identifiable, Equatable, Hashable, Sendable {
    public let id: ID
    public let title: String
    public let stl: Bool?
    public let ltl: Bool?
    public let insertFeeds: Bool?
    public let withMediaOnly: Bool?
    public let ignoreReblog: Bool?
    public let accountsCount: Int?
    public let domainsCount: Int?
    public let tagsCount: Int?
    public let keywordsCount: Int?
    public let favourite: Bool?
    public let list: List?

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

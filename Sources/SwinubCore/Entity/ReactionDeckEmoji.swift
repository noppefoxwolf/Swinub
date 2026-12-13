import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/リアクションデッキAPI
public struct ReactionDeckEmoji: Codable, Equatable, Hashable, Sendable {
    public let name: String
    public let url: URL?
    public let staticUrl: URL?
    public let width: Int?
    public let height: Int?
}

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct AntennaTags: Codable, Equatable, Hashable, Sendable {
    public let tags: [String]
    public let excludeTags: [String]
}

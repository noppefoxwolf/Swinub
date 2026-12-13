/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct AntennaKeywords: Codable, Equatable, Hashable, Sendable {
    public let keywords: [String]
    public let excludeKeywords: [String]
}

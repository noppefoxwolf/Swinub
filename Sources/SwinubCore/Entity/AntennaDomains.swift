/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct AntennaDomains: Codable, Equatable, Hashable, Sendable {
    public let domains: [String]
    public let excludeDomains: [String]
}

import Foundation

/// Statistics from the joinmastodon.org server directory.
public struct ServerDirectoryStatistic: Codable, Hashable, Sendable {
    public let period: String
    public let serverCount: String
    public let userCount: String
    public let activeUserCount: String
}

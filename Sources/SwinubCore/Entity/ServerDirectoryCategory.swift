import Foundation

/// A category in the joinmastodon.org server directory.
public struct ServerDirectoryCategory: Codable, Hashable, Sendable {
    public let category: String
    public let serversCount: Int
}

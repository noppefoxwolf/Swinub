import Foundation

/// A language in the joinmastodon.org server directory.
public struct ServerDirectoryLanguage: Codable, Hashable, Sendable {
    public let locale: String
    public let language: String?
    public let serversCount: Int
}

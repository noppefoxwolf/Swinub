import Foundation

/// A server listed in the joinmastodon.org server directory.
public struct ServerDirectoryServer: Codable, Hashable, Sendable {
    public let domain: String
    public let version: String
    public let description: String
    public let languages: [String]
    public let region: String
    public let categories: [String]
    public let proxiedThumbnail: String
    public let blurhash: String?
    public let totalUsers: Int
    public let lastWeekUsers: Int
    public let approvalRequired: Bool
    public let languageOverride: [String]?
    public let legalBodyType: String?
    public let language: String
    public let category: String
}

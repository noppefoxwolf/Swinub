import Foundation

public struct ServerDirectoryStatistic: Codable, Hashable, Sendable {
    public let period: String
    public let serverCount: String
    public let userCount: String
    public let activeUserCount: String
}

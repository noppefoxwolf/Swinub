import Foundation

public struct ServerDirectoryLanguage: Codable, Hashable, Sendable {
    public let locale: String
    public let language: String?
    public let serversCount: Int
}

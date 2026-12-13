import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Application/
public struct StatusApplication: Codable, Sendable {
    public let name: String
    public let website: URL?
}
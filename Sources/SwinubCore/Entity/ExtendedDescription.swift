import Foundation

// https://docs.joinmastodon.org/entities/ExtendedDescription/
public struct ExtendedDescription: Codable, Sendable {
    public let updatedAt: Date
    public let content: String
}

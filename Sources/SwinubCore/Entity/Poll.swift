import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Poll/
public struct Poll: Codable, Identifiable, Sendable {
    public let id: ID
    public let expiresAt: Date?
    public let expired: Bool
    public let multiple: Bool
    public let votesCount: Int
    public let votersCount: Int?
    public let options: [PollOption]
    public let emojis: [CustomEmoji]
    public let voted: Bool?
    public let ownVotes: [Int]?

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

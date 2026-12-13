import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/V1_Filter/
public struct FilterV1: Codable, Identifiable, Hashable, Sendable {
    public let id: ID
    public let phrase: String
    public let context: [FilterContextV1]
    public let expiresAt: Date?
    public let irreversible: Bool
    public let wholeWord: Bool

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

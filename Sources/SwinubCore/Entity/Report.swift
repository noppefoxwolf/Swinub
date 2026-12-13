import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Report/
public struct Report: Codable, Identifiable, Sendable {
    public let id: ID
    public let actionTaken: Bool?
    public let actionTakenAt: Date?
    public let category: String?
    public let comment: String?
    public let forwarded: Bool?
    public let createdAt: Date?
    public let statusIDs: [Status.ID]?
    public let ruleIDs: [String]?
    public let collectionIDs: [String]?
    public let targetAccount: Account?

    enum CodingKeys: String, CodingKey {
        case id, actionTaken, actionTakenAt, category, comment, forwarded, createdAt
        case statusIDs = "statusIds"
        case ruleIDs = "ruleIds"
        case collectionIDs = "collectionIds"
        case targetAccount
    }

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

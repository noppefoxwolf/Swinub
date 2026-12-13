import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Filter/
public struct Filter: Codable, Identifiable, Hashable, Sendable {
    public let id: ID
    public let title: String
    public let context: [FilterContext]
    public let expiresAt: Date?
    public let filterAction: FilterAction
    public let keywords: [FilterKeyword]?
    public let statuses: [FilterStatus]?

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

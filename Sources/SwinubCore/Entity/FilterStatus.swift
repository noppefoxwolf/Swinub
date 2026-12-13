/// - SeeAlso: https://docs.joinmastodon.org/entities/FilterStatus/
public struct FilterStatus: Codable, Hashable, Sendable {
    public let id: ID
    public let statusID: Status.ID

    enum CodingKeys: String, CodingKey {
        case id
        case statusID = "statusId"
    }

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

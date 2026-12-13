/// - SeeAlso: https://docs.joinmastodon.org/entities/List/
public struct List: Codable, Identifiable, Equatable, Hashable, Sendable {
    public init(
        id: ID,
        title: String,
        repliesPolicy: String? = nil,
        exclusive: Bool? = nil
    ) {
        self.id = id
        self.title = title
        self.repliesPolicy = repliesPolicy
        self.exclusive = exclusive
    }

    public let id: ID
    public let title: String
    // https://docs.joinmastodon.org/entities/List/#replies_policy
    public let repliesPolicy: String?
    // https://docs.joinmastodon.org/entities/List/#exclusive
    public let exclusive: Bool?

    public var repliesPolicyValue: RepliesPolicy? {
        repliesPolicy.flatMap(RepliesPolicy.init(rawValue:))
    }

    public enum RepliesPolicy: String, Codable, Hashable, Sendable, CaseIterable {
        case followed
        case list
        case none
    }

    public struct ID: Equatable, Hashable, Sendable, Codable, CustomStringConvertible {
        public let rawValue: String
        public var description: String { rawValue }

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let stringValue = try? container.decode(String.self) {
                self.rawValue = stringValue
            } else {
                let intValue = try container.decode(Int64.self)
                self.rawValue = String(intValue)
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
}

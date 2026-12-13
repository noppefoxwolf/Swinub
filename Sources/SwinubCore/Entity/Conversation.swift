/// - SeeAlso: https://docs.joinmastodon.org/entities/Conversation/
public struct Conversation: Codable, Sendable {
    public let id: ID
    public let unread: Bool
    public let accounts: [Account]
    public let lastStatus: Status?

    public struct ID: Equatable, Hashable, Sendable, Codable, CustomStringConvertible {
        public let rawValue: String
        public var description: String { rawValue }

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            self.rawValue = try container.decode(String.self)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
}

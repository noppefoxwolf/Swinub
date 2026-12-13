// https://docs.joinmastodon.org/entities/FeaturedTag/
public struct FeaturedTag: Codable, Identifiable, Sendable {
    public let id: ID
    public let name: String
    public let statusesCount: Int
    /// ISO 8601 date string as returned by the server.
    ///
    /// This stays a `String` rather than a `Date` because Mastodon returns a
    /// date only (for example `"2024-09-06"`) here, not a date-time;
    /// converting it would invent a time of day the server did not provide.
    public let lastStatusAt: String?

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

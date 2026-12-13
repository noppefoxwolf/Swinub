import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct Antenna: Codable, Identifiable, Equatable, Hashable, Sendable {
    public let id: ID
    public let title: String
    public let stl: Bool?
    public let ltl: Bool?
    public let insertFeeds: Bool?
    public let withMediaOnly: Bool?
    public let ignoreReblog: Bool?
    public let accountsCount: Int?
    public let domainsCount: Int?
    public let tagsCount: Int?
    public let keywordsCount: Int?
    public let favourite: Bool?
    public let list: List?

    public struct ID: Equatable, Hashable, Sendable, Codable, CustomStringConvertible {
        public let rawValue: String
        public var description: String { rawValue }
        public init(rawValue: String) { self.rawValue = rawValue }
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let stringValue = try? container.decode(String.self) {
                self.rawValue = stringValue
            } else {
                self.rawValue = String(try container.decode(Int64.self))
            }
        }
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
}

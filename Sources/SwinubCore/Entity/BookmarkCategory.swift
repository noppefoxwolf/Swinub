import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/serializers/rest/bookmark_category_serializer.rb
public struct BookmarkCategory: Codable, Identifiable, Equatable, Hashable, Sendable {
    public let id: ID
    public let title: String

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

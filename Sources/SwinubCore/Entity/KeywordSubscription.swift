import Foundation

/// Fedibird extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/keyword_subscribes_serializer.rb
public struct KeywordSubscription: Codable, Identifiable, Equatable, Hashable, Sendable {
    public init(
        id: ID,
        name: String? = nil,
        keyword: String,
        excludeKeyword: String? = nil,
        ignoreCase: Bool? = nil,
        regexp: Bool? = nil,
        ignoreBlock: Bool? = nil,
        disabled: Bool? = nil,
        matchHashtags: Bool? = nil,
        matchURLs: Bool? = nil
    ) {
        self.id = id
        self.name = name
        self.keyword = keyword
        self.excludeKeyword = excludeKeyword
        self.ignoreCase = ignoreCase
        self.regexp = regexp
        self.ignoreBlock = ignoreBlock
        self.disabled = disabled
        self.matchHashtags = matchHashtags
        self.matchURLs = matchURLs
    }

    public let id: ID
    public let name: String?
    public let keyword: String
    public let excludeKeyword: String?
    public let ignoreCase: Bool?
    public let regexp: Bool?
    public let ignoreBlock: Bool?
    public let disabled: Bool?
    public let matchHashtags: Bool?
    public let matchURLs: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case keyword
        case excludeKeyword 
        case ignoreCase = "ignorecase"
        case regexp
        case ignoreBlock 
        case disabled
        case matchHashtags 
        case matchURLs 
    }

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

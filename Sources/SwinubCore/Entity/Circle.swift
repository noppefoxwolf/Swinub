import Foundation

/// Fedibird / Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/serializers/rest/circle_serializer.rb
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/serializers/rest/circle_serializer.rb
public struct Circle: Codable, Identifiable, Equatable, Hashable, Sendable {
    public init(
        id: ID,
        title: String
    ) {
        self.id = id
        self.title = title
    }

    public let id: ID
    public let title: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
    }

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

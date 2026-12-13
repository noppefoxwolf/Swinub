import Foundation

/// Kmyblue extension entity (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/serializers/rest/bookmark_category_serializer.rb
public struct BookmarkCategory: Codable, Identifiable, Equatable, Hashable, Sendable {
    public let id: ID
    public let title: String

    public struct ID: MastodonID {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct GetV1StatusesBookmarkCategories: HTTPEndpointRequest, Sendable {
    public typealias Response = [BookmarkCategory]

    public init(id: Status.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Status.ID
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(id)/bookmark_categories" }
}

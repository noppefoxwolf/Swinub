import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct GetV1BookmarkCategory: HTTPEndpointRequest, Sendable {
    public typealias Response = BookmarkCategory

    public init(id: BookmarkCategory.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: BookmarkCategory.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/bookmark_categories/\(id)" }
}

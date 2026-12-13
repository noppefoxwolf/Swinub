import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct PutV1BookmarkCategory: HTTPEndpointRequest, Sendable {
    public typealias Response = BookmarkCategory

    public init(id: BookmarkCategory.ID, title: String, authorization: Authorization) {
        self.id = id
        self.title = title
        self.authorization = authorization
    }

    public let id: BookmarkCategory.ID
    public let title: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/bookmark_categories/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["title"] = title
        return .jsonObject(json)
    }
}

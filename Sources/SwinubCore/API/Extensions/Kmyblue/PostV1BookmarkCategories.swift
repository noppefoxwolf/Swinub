import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct PostV1BookmarkCategories: HTTPEndpointRequest, Sendable {
    public typealias Response = BookmarkCategory

    public init(title: String, authorization: Authorization) {
        self.title = title
        self.authorization = authorization
    }

    public let title: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/bookmark_categories" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["title"] = title
        return .jsonObject(json)
    }
}

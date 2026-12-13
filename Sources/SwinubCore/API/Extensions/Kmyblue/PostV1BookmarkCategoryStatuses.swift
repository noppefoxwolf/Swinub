import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct PostV1BookmarkCategoryStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1BookmarkCategoryStatusesResponse

    public init(id: BookmarkCategory.ID, statusIDs: [Status.ID], authorization: Authorization) {
        self.id = id
        self.statusIDs = statusIDs
        self.authorization = authorization
    }

    public let id: BookmarkCategory.ID
    public let statusIDs: [Status.ID]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/bookmark_categories/\(id)/statuses" }
    public var body: EndpointRequestBody? {
        .jsonObject(["status_ids": statusIDs.map(\.rawValue)])
    }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/blob/kb_development/app/controllers/api/v1/bookmark_categories_controller.rb
public struct PostV1BookmarkCategoryStatusesResponse: Codable, Sendable {}

import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/リスト・アンテナお気に入りAPI
public struct PostV1ListUnfavourite: HTTPEndpointRequest, Sendable {
    public typealias Response = List

    public init(id: List.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: List.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/lists/\(id)/unfavourite" }
}

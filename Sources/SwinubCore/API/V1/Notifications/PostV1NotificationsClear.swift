import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/notifications/#clear
public struct PostV1NotificationsClear: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1NotificationsClearResponse

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/notifications/clear" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/notifications/#clear
public struct PostV1NotificationsClearResponse: Codable, Sendable {}

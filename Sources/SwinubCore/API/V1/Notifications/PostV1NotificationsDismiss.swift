import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/notifications/#dismiss
public struct PostV1NotificationsDismiss: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1NotificationsDismissResponse

    public init(id: Notification.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Notification.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/notifications/dismiss" }
    public var body: EndpointRequestBody? {
        .jsonObject(["id": id.rawValue])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/notifications/#dismiss-deprecated
public struct PostV1NotificationsDismissResponse: Codable, Sendable {}

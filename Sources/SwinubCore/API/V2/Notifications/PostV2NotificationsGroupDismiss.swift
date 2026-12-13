import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/grouped_notifications/#dismiss-group
public struct PostV2NotificationsGroupDismiss: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV2NotificationsGroupDismissResponse

    public init(groupKey: String, authorization: Authorization) {
        self.groupKey = groupKey
        self.authorization = authorization
    }

    public let groupKey: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v2/notifications/\(groupKey)/dismiss" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/grouped_notifications/#dismiss-group
public struct PostV2NotificationsGroupDismissResponse: Codable, Sendable {}

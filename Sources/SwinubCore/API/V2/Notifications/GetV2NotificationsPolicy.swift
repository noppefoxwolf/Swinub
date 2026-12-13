import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/notifications/#get-policy
public struct GetV2NotificationsPolicy: HTTPEndpointRequest, Sendable {
    public typealias Response = NotificationPolicy

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v2/notifications/policy" }
}

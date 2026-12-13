import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/push/#delete
public struct DeleteV1PushSubscription: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1PushSubscriptionResponse

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/push/subscription" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/push/#delete
public struct DeleteV1PushSubscriptionResponse: Codable, Sendable {}

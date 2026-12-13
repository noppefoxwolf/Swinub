import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/follow_requests/#accept
public struct PostV1FollowRequestsAuthorize: HTTPEndpointRequest, Sendable {
    public typealias Response = Relationship

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public var byAccountID: Account.ID { authorization.accountID }
    public let authorization: Authorization
    public var host: String { authorization.host }
    public var path: String { "/api/v1/follow_requests/\(accountID)/authorize" }
    public let method: HTTPRequest.Method = .post
}

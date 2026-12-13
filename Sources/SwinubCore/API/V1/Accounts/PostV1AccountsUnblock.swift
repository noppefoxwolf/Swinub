import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#unblock
public struct PostV1AccountsUnblock: HTTPEndpointRequest, Sendable {
    public typealias Response = Relationship

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public var byAccountID: Account.ID { authorization.accountID }
    public let authorization: Authorization
    public var host: String { authorization.host }
    public var path: String { "/api/v1/accounts/\(accountID)/unblock" }
    public let method: HTTPRequest.Method = .post
}

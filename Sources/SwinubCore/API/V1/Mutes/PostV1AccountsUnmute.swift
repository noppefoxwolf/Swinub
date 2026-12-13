import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/accounts/#mute
public struct PostV1AccountsUnmute: HTTPEndpointRequest, Sendable {
    public typealias Response = Relationship

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }
    public let accountID: Account.ID
    public let authorization: Authorization
    public var byAccountID: Account.ID { authorization.accountID }
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/accounts/\(accountID)/unmute" }
}

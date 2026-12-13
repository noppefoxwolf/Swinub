import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/endorsements/#pin
public struct PostV1AccountsPin: HTTPEndpointRequest, Sendable {
    public typealias Response = Relationship

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/accounts/\(accountID)/pin" }
}

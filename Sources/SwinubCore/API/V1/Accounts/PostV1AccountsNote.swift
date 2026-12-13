import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/accounts/#note
public struct PostV1AccountsNote: HTTPEndpointRequest, Sendable {
    public typealias Response = Relationship

    public init(id: Account.ID, comment: String, authorization: Authorization) {
        self.accountID = id
        self.comment = comment
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let comment: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/accounts/\(accountID)/note" }
    public var body: EndpointRequestBody? {
        .jsonObject(["comment": comment])
    }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/accounts/#lists
public struct GetV1AccountLists: HTTPEndpointRequest, Sendable {
    public typealias Response = [List]

    public init(accountID: Account.ID, authorization: Authorization) {
        self.accountID = accountID
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(accountID)/lists" }
}

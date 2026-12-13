import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#get
public struct GetV1AccountsByID: HTTPEndpointRequest, Sendable {
    public typealias Response = Account

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let authorization: Authorization
    public var path: String { "/api/v1/accounts/\(accountID)" }
    public let method: HTTPRequest.Method = .get
    public var host: String { authorization.host }
}

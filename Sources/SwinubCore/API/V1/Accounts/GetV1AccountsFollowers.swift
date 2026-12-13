import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#followers
public struct GetV1AccountsFollowers: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }
    public let accountID: Account.ID
    public let authorization: Authorization
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(accountID)/followers" }
    public var host: String { authorization.host }
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "limit", value: "40")
        ]
    }
}

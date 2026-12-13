import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#index
public struct GetV1Accounts: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(ids: [Account.ID], authorization: Authorization) {
        self.ids = ids
        self.authorization = authorization
    }

    public let ids: [Account.ID]
    public let authorization: Authorization
    public var path: String { "/api/v1/accounts" }
    public let method: HTTPRequest.Method = .get
    public var host: String { authorization.host }
    public var queryItems: [URLQueryItem] {
        ids.map { id in
            URLQueryItem(name: "id[]", value: id.rawValue)
        }
    }
}

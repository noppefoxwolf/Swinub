import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/accounts/#familiar_followers
public struct GetV1AccountsFamiliarFollowers: HTTPEndpointRequest, Sendable {
    public typealias Response = [FamiliarFollowersResult]

    public init(ids: [Account.ID], authorization: Authorization) {
        self.accountIDs = ids
        self.authorization = authorization
    }

    public let accountIDs: [Account.ID]
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/familiar_followers" }
    public var queryItems: [URLQueryItem] {
        accountIDs.map { URLQueryItem(name: "id[]", value: $0.rawValue) }
    }
}

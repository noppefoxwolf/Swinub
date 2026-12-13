import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#accounts-add
public struct PostV1ListAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1ListAccountsResponse

    public init(
        id: List.ID,
        accountIDs: [Account.ID],
        authorization: Authorization
    ) {
        self.id = id
        self.accountIDs = accountIDs
        self.authorization = authorization
    }

    public let id: List.ID
    public let accountIDs: [Account.ID]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/lists/\(id)/accounts" }
    public var body: EndpointRequestBody? {
        .jsonObject([
            "account_ids": accountIDs.map(\.rawValue)
        ])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/lists/#accounts-add
public struct PostV1ListAccountsResponse: Codable, Sendable {}

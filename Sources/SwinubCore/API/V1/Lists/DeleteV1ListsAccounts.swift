import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#accounts-remove
public struct DeleteV1ListsAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1ListAccountsResponse

    public init(
        listID: List.ID,
        accountIDs: [Account.ID],
        authorization: Authorization
    ) {
        self.listID = listID
        self.accountIDs = accountIDs
        self.authorization = authorization
    }

    public let listID: List.ID
    public let accountIDs: [Account.ID]
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/lists/\(listID)/accounts" }
    public var body: EndpointRequestBody? {
        .jsonObject([
            "account_ids": accountIDs.map(\.rawValue)
        ])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/lists/#accounts-remove
public struct DeleteV1ListAccountsResponse: Codable, Sendable {}

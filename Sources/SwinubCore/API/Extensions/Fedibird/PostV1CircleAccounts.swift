import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles/accounts_controller.rb
public struct PostV1CircleAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1CircleAccountsResponse

    public init(
        id: Circle.ID,
        accountIDs: [Account.ID],
        authorization: Authorization
    ) {
        self.id = id
        self.accountIDs = accountIDs
        self.authorization = authorization
    }

    public let id: Circle.ID
    public let accountIDs: [Account.ID]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/circles/\(id)/accounts" }
    public var body: EndpointRequestBody? {
        return .jsonObject(["account_ids": accountIDs.map(\.rawValue)])
    }
}

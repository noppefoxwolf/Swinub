import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/lists/subscribes_controller.rb
public struct DeleteV1ListsSubscriptions: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1ListsSubscriptionsResponse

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
    public var path: String { "/api/v1/lists/\(listID)/subscribes" }
    public var body: EndpointRequestBody? {
        return .jsonObject(["account_ids": accountIDs.map(\.rawValue)])
    }
}

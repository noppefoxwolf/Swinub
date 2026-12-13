import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct PostV1AntennaExcludeAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1AntennaExcludeAccountsResponse

    public init(id: Antenna.ID, accountIDs: [Account.ID], authorization: Authorization) {
        self.id = id
        self.accountIDs = accountIDs
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let accountIDs: [Account.ID]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/antennas/\(id)/exclude_accounts" }
    public var body: EndpointRequestBody? {
        .jsonObject(["account_ids": accountIDs.map(\.rawValue)])
    }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct PostV1AntennaExcludeAccountsResponse: Codable, Sendable {}

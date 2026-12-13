import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles/accounts_controller.rb
public struct GetV1CircleAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        id: Circle.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Circle.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/circles/\(id)/accounts" }
}

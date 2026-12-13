import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/statuses/mentioned_by_accounts_controller.rb
public struct GetV1StatusesMentionedBy: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        id: Status.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Status.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(id)/mentioned_by" }
}

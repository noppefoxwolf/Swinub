import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/accounts/conversations_controller.rb
public struct GetV1AccountConversations: HTTPEndpointRequest, Sendable {
    public typealias Response = [Conversation]

    public init(
        id: Account.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(id)/conversations" }
}

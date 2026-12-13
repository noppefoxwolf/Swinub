import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/conversations_controller.rb
public struct PostV1ConversationsUnread: HTTPEndpointRequest, Sendable {
    public typealias Response = Conversation

    public init(
        id: Conversation.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Conversation.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/conversations/\(id)/unread" }
}

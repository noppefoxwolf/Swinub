import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/conversations/#read
public struct PostV1ConversationsRead: HTTPEndpointRequest, Sendable {
    public typealias Response = Conversation

    public init(id: Conversation.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Conversation.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/conversations/\(id)/read" }
}

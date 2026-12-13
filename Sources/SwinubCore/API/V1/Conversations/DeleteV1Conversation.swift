import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/conversations/#delete
public struct DeleteV1Conversation: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1ConversationResponse

    public init(id: Conversation.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Conversation.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/conversations/\(id)" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/conversations/#delete
public struct DeleteV1ConversationResponse: Codable, Sendable {}

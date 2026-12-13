import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/リアクションデッキAPI
public struct PostV1ReactionDeck: HTTPEndpointRequest, Sendable {
    public typealias Response = [ReactionDeckEmoji]

    public init(emojis: [String], authorization: Authorization) {
        self.emojis = emojis
        self.authorization = authorization
    }

    public let emojis: [String]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/reaction_deck" }
    public var body: EndpointRequestBody? {
        .jsonObject(["emojis": emojis])
    }
}

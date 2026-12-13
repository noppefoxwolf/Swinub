import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/リアクションデッキAPI
public struct GetV1ReactionDeck: HTTPEndpointRequest, Sendable {
    public typealias Response = [ReactionDeckEmoji]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/reaction_deck" }
}

import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/emoji_reaction_emojis_controller.rb
public struct GetV1EmojiReactionsEmojis: HTTPEndpointRequest, Sendable {
    public typealias Response = [EmojiReactionEmoji]

    public init(
        authorization: Authorization
    ) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/emoji_reactions/emojis" }
}

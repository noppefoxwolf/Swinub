import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/hashtag_mutes_controller.rb
public struct DeleteV1HashtagMute: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1HashtagMuteResponse

    public init(
        id: Filter.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Filter.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/hashtag_mutes/\(id)" }
}

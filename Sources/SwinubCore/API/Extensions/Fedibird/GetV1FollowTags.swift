import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/follow_tags_controller.rb
public struct GetV1FollowTags: HTTPEndpointRequest, Sendable {
    public typealias Response = [FollowTag]

    public init(
        authorization: Authorization
    ) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/follow_tags" }
}

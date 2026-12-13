import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/hashtag_mutes_controller.rb
public struct GetV1HashtagMutes: HTTPEndpointRequest, Sendable {
    public typealias Response = [Filter]

    public init(
        authorization: Authorization
    ) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/hashtag_mutes" }
}

import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/keyword_subscribes_controller.rb
public struct GetV1KeywordSubscribe: HTTPEndpointRequest, Sendable {
    public typealias Response = KeywordSubscribe

    public init(
        id: KeywordSubscribe.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: KeywordSubscribe.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/keyword_subscribes/\(id)" }
}

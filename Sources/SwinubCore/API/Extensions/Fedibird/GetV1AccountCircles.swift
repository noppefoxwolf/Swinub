import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/accounts/circles_controller.rb
public struct GetV1AccountCircles: HTTPEndpointRequest, Sendable {
    public typealias Response = [Circle]

    public init(
        id: Account.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(id)/circles" }
}

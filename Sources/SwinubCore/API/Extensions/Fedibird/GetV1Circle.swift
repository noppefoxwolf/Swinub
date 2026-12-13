import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles_controller.rb
public struct GetV1Circle: HTTPEndpointRequest, Sendable {
    public typealias Response = Circle

    public init(
        id: Circle.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Circle.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/circles/\(id)" }
}

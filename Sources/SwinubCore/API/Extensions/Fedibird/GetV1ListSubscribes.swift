import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/lists/subscribes_controller.rb
public struct GetV1ListSubscribes: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        listID: List.ID,
        authorization: Authorization
    ) {
        self.listID = listID
        self.authorization = authorization
    }

    public let listID: List.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/lists/\(listID)/subscribes" }
}

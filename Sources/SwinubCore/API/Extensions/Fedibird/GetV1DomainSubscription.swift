import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/domain_subscribes_controller.rb
public struct GetV1DomainSubscription: HTTPEndpointRequest, Sendable {
    public typealias Response = DomainSubscription

    public init(
        id: DomainSubscription.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: DomainSubscription.ID
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/domain_subscribes/\(id)" }
}

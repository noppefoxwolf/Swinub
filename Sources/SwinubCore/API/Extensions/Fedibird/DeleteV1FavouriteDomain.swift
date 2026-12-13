import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/favourite_domains_controller.rb
public struct DeleteV1FavouriteDomain: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1FavouriteDomainResponse

    public init(
        id: FavouriteDomain.ID,
        authorization: Authorization
    ) {
        self.id = id
        self.authorization = authorization
    }

    public let id: FavouriteDomain.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/favourite_domains/\(id)" }
}

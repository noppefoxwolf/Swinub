import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/favourite_domains_controller.rb
public struct PutV1FavouriteDomain: HTTPEndpointRequest, Sendable {
    public typealias Response = FavouriteDomain

    public init(
        id: FavouriteDomain.ID,
        name: String,
        authorization: Authorization
    ) {
        self.id = id
        self.name = name
        self.authorization = authorization
    }

    public let id: FavouriteDomain.ID
    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/favourite_domains/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["name"] = name
        return .jsonObject(json)
    }
}

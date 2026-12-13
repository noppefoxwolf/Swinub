import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/favourite_tags_controller.rb
public struct PutV1FavouriteTag: HTTPEndpointRequest, Sendable {
    public typealias Response = FavouriteTag

    public init(
        id: FavouriteTag.ID,
        name: String,
        authorization: Authorization
    ) {
        self.id = id
        self.name = name
        self.authorization = authorization
    }

    public let id: FavouriteTag.ID
    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/favourite_tags/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["name"] = name
        return .jsonObject(json)
    }
}

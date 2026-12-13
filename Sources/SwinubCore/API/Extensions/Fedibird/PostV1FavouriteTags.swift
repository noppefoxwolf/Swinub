import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/favourite_tags_controller.rb
public struct PostV1FavouriteTags: HTTPEndpointRequest, Sendable {
    public typealias Response = FavouriteTag

    public init(
        name: String,
        authorization: Authorization
    ) {
        self.name = name
        self.authorization = authorization
    }

    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/favourite_tags" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["name"] = name
        return .jsonObject(json)
    }
}

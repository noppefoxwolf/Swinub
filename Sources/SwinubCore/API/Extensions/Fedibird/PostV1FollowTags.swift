import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/follow_tags_controller.rb
public struct PostV1FollowTags: HTTPEndpointRequest, Sendable {
    public typealias Response = FollowTag

    public init(
        name: String,
        mediaOnly: Bool? = nil,
        authorization: Authorization
    ) {
        self.name = name
        self.mediaOnly = mediaOnly
        self.authorization = authorization
    }

    public let name: String
    public let mediaOnly: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/follow_tags" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["name"] = name
        if let mediaOnly {
            json["media_only"] = mediaOnly
        }
        return .jsonObject(json)
    }
}

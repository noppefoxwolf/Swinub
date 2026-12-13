import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/follow_tags_controller.rb
public struct PutV1FollowTag: HTTPEndpointRequest, Sendable {
    public typealias Response = FollowTag

    public init(
        id: FollowTag.ID,
        name: String? = nil,
        mediaOnly: Bool? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.name = name
        self.mediaOnly = mediaOnly
        self.authorization = authorization
    }

    public let id: FollowTag.ID
    public let name: String?
    public let mediaOnly: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/follow_tags/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let name {
            json["name"] = name
        }
        if let mediaOnly {
            json["media_only"] = mediaOnly
        }
        return .jsonObject(json)
    }
}

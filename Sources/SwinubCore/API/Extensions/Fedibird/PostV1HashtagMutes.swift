import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/hashtag_mutes_controller.rb
public struct PostV1HashtagMutes: HTTPEndpointRequest, Sendable {
    public typealias Response = Filter

    public init(
        name: String,
        expiresIn: Int? = nil,
        authorization: Authorization
    ) {
        self.name = name
        self.expiresIn = expiresIn
        self.authorization = authorization
    }

    public let name: String
    public let expiresIn: Int?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/hashtag_mutes" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["name"] = name
        if let expiresIn {
            json["expires_in"] = expiresIn
        }
        return .jsonObject(json)
    }
}

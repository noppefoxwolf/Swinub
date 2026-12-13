import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles_controller.rb
public struct PostV1Circles: HTTPEndpointRequest, Sendable {
    public typealias Response = Circle

    public init(
        title: String,
        authorization: Authorization
    ) {
        self.title = title
        self.authorization = authorization
    }

    public let title: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/circles" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["title"] = title
        return .jsonObject(json)
    }
}

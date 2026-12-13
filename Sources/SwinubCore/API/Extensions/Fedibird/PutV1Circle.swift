import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles_controller.rb
public struct PutV1Circle: HTTPEndpointRequest, Sendable {
    public typealias Response = Circle

    public init(
        id: Circle.ID,
        title: String,
        authorization: Authorization
    ) {
        self.id = id
        self.title = title
        self.authorization = authorization
    }

    public let id: Circle.ID
    public let title: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/circles/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        json["title"] = title
        return .jsonObject(json)
    }
}

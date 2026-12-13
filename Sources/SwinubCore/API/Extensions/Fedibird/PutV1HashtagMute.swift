import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/hashtag_mutes_controller.rb
public struct PutV1HashtagMute: HTTPEndpointRequest, Sendable {
    public typealias Response = Filter

    public init(
        id: Filter.ID,
        name: String? = nil,
        expiresIn: Int? = nil,
        preserveExpiry: Bool? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.name = name
        self.expiresIn = expiresIn
        self.preserveExpiry = preserveExpiry
        self.authorization = authorization
    }

    public let id: Filter.ID
    public let name: String?
    public let expiresIn: Int?
    public let preserveExpiry: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/hashtag_mutes/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let name {
            json["name"] = name
        }
        if let expiresIn {
            json["expires_in"] = expiresIn
        }
        if let preserveExpiry {
            json["preserve_expiry"] = preserveExpiry
        }
        return .jsonObject(json)
    }
}

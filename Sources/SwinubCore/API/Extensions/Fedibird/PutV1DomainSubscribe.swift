import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/domain_subscribes_controller.rb
public struct PutV1DomainSubscribe: HTTPEndpointRequest, Sendable {
    public typealias Response = DomainSubscribe

    public init(
        id: DomainSubscribe.ID,
        domain: String? = nil,
        listID: String? = nil,
        excludeReblog: Bool? = nil,
        mediaOnly: Bool? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.domain = domain
        self.listID = listID
        self.excludeReblog = excludeReblog
        self.mediaOnly = mediaOnly
        self.authorization = authorization
    }

    public let id: DomainSubscribe.ID
    public let domain: String?
    public let listID: String?
    public let excludeReblog: Bool?
    public let mediaOnly: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/domain_subscribes/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let domain {
            json["domain"] = domain
        }
        if let listID {
            json["list_id"] = listID
        }
        if let excludeReblog {
            json["exclude_reblog"] = excludeReblog
        }
        if let mediaOnly {
            json["media_only"] = mediaOnly
        }
        return .jsonObject(json)
    }
}

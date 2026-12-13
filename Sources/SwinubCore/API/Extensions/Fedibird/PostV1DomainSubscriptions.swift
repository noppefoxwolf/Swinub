import Foundation
import HTTPTypes

// https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/domain_subscribes_controller.rb
public struct PostV1DomainSubscriptions: HTTPEndpointRequest, Sendable {
    public typealias Response = DomainSubscription

    public init(
        domain: String,
        listID: List.ID? = nil,
        excludeReblog: Bool? = nil,
        mediaOnly: Bool? = nil,
        authorization: Authorization
    ) {
        self.domain = domain
        self.listID = listID
        self.excludeReblog = excludeReblog
        self.mediaOnly = mediaOnly
        self.authorization = authorization
    }

    public let domain: String
    public let listID: List.ID?
    public let excludeReblog: Bool?
    public let mediaOnly: Bool?
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/domain_subscribes" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [
            "domain": domain
        ]
        if let listID {
            json["list_id"] = listID.rawValue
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

import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeDomains: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1AntennaExcludeDomainsResponse

    public init(id: Antenna.ID, domains: [String], authorization: Authorization) {
        self.id = id
        self.domains = domains
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let domains: [String]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/antennas/\(id)/exclude_domains" }
    public var body: EndpointRequestBody? {
        .jsonObject(["domains": domains])
    }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeDomainsResponse: Codable, Sendable {}

import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1AntennaExcludeKeywordsResponse

    public init(id: Antenna.ID, keywords: [String], authorization: Authorization) {
        self.id = id
        self.keywords = keywords
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let keywords: [String]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/antennas/\(id)/exclude_keywords" }
    public var body: EndpointRequestBody? {
        .jsonObject(["keywords": keywords])
    }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeKeywordsResponse: Codable, Sendable {}

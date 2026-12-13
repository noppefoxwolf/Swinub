import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeTags: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1AntennaExcludeTagsResponse

    public init(id: Antenna.ID, tags: [String], authorization: Authorization) {
        self.id = id
        self.tags = tags
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let tags: [String]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/antennas/\(id)/exclude_tags" }
    public var body: EndpointRequestBody? {
        .jsonObject(["tags": tags])
    }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaExcludeTagsResponse: Codable, Sendable {}

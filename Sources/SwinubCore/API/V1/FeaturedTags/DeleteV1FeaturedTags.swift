import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/featured_tags/#unfeature
public struct DeleteV1FeaturedTags: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1FeaturedTagsResponse

    public init(id: FeaturedTag.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: FeaturedTag.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/featured_tags/\(id)" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/featured_tags/#unfeature
public struct DeleteV1FeaturedTagsResponse: Codable, Sendable {}

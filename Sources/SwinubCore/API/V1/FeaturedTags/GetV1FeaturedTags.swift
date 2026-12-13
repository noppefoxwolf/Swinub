import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/featured_tags/#get
public struct GetV1FeaturedTags: HTTPEndpointRequest, Sendable {
    public typealias Response = [FeaturedTag]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/featured_tags" }
}

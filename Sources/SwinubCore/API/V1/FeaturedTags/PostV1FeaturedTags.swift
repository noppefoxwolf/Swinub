import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/featured_tags/#feature
public struct PostV1FeaturedTags: HTTPEndpointRequest, Sendable {
    public typealias Response = FeaturedTag

    public init(name: String, authorization: Authorization) {
        self.name = name
        self.authorization = authorization
    }

    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/featured_tags" }
    public var body: EndpointRequestBody? {
        .jsonObject(["name": name])
    }
}

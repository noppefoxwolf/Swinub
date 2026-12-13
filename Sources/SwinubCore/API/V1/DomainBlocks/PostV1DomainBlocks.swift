import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/domain_blocks/#block
public struct PostV1DomainBlocks: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1DomainBlocksResponse

    public init(domain: String, authorization: Authorization) {
        self.domain = domain
        self.authorization = authorization
    }

    public let domain: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/domain_blocks" }
    public var body: EndpointRequestBody? {
        .jsonObject(["domain": domain])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/domain_blocks/#block
public struct PostV1DomainBlocksResponse: Codable, Sendable {}

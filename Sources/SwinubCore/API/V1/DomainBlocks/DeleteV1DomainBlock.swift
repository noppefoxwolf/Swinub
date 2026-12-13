import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/domain_blocks/#unblock
public struct DeleteV1DomainBlock: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1DomainBlocksResponse

    public init(domain: String, authorization: Authorization) {
        self.domain = domain
        self.authorization = authorization
    }

    public let domain: String
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/domain_blocks" }
    public var body: EndpointRequestBody? {
        .jsonObject(["domain": domain])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/domain_blocks/#unblock
public struct DeleteV1DomainBlocksResponse: Codable, Sendable {}

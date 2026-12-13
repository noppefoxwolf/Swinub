import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/blocks/#get
public struct GetV1Blocks: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/blocks" }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#peers
public struct GetV1InstancePeers: HTTPEndpointRequest, Sendable {
    public typealias Response = [String]
    public typealias AuthorizationValue = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let authorization: Authorization?
    public let host: String
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/peers" }
}

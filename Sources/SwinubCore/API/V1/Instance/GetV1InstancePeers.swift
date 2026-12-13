import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#peers
public struct GetV1InstancePeers: HTTPEndpointRequest, Sendable {
    public typealias Response = [String]
    public typealias AuthorizationType = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public var authorization: Authorization?
    public let host: String
    public var authority: String { host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/peers" }
}

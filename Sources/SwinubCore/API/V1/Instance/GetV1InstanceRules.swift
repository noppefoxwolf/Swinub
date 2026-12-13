import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#rules
public struct GetV1InstanceRules: HTTPEndpointRequest, Sendable {
    public typealias Response = [Rule]
    public typealias AuthorizationType = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let host: String
    public var authorization: Authorization?
    public var authority: String { host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/rules" }
}

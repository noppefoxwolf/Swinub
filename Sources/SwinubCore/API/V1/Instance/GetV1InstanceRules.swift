import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#rules
public struct GetV1InstanceRules: HTTPEndpointRequest, Sendable {
    public typealias Response = [InstanceRule]
    public typealias AuthorizationValue = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let host: String
    public let authorization: Authorization?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/rules" }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#extended_description
public struct GetV1InstanceExtendedDescription: HTTPEndpointRequest, Sendable {
    public typealias Response = ExtendedDescription
    public typealias AuthorizationType = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let host: String
    public var authorization: Authorization?
    public var authority: String { host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/extended_description" }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#extended_description
public struct GetV1InstanceExtendedDescription: HTTPEndpointRequest, Sendable {
    public typealias Response = ExtendedDescription
    public typealias AuthorizationValue = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let host: String
    public let authorization: Authorization?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/extended_description" }
}

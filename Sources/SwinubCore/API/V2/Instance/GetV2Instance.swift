import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/instance/#v2
public struct GetV2Instance: HTTPEndpointRequest, Sendable {
    public typealias Response = InstanceV2
    public typealias AuthorizationType = Authorization?

    public init(host: String) {
        self.host = host
    }

    let host: String
    public var authorization: Authorization?
    public var authority: String { host }
    public var path: String { "/api/v2/instance" }
    public let method: HTTPRequest.Method = .get
}

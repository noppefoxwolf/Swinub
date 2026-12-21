import Foundation
import HTTPTypes

/// Discovers a server's NodeInfo document via `/.well-known/nodeinfo`.
/// - SeeAlso: https://nodeinfo.diaspora.software/
public struct GetWellKnownNodeInfo: HTTPEndpointRequest, Sendable {
    public typealias Response = GetWellKnownNodeInfoResponse
    public typealias AuthorizationValue = Never

    public init(host: String) {
        self.host = host
    }

    public var path: String { "/.well-known/nodeinfo" }
    public let method: HTTPRequest.Method = .get
    public let host: String
}

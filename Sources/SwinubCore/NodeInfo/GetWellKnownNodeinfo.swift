import Foundation
import HTTPTypes

/// Response of the NodeInfo discovery endpoint (`/.well-known/nodeinfo`).
/// - SeeAlso: https://nodeinfo.diaspora.software/
public struct GetWellKnownNodeinfoResponse: Codable, Sendable {
    public let links: [NodeInfoLink]
}

/// Discovers a server's NodeInfo document via `/.well-known/nodeinfo`.
/// - SeeAlso: https://nodeinfo.diaspora.software/
public struct GetWellKnownNodeinfo: HTTPEndpointRequest, Sendable {
    public typealias Response = GetWellKnownNodeinfoResponse
    public typealias AuthorizationType = Never

    public init(host: String) {
        authority = host
    }

    public var path: String { "/.well-known/nodeinfo" }
    public let method: HTTPRequest.Method = .get
    public let authority: String
}

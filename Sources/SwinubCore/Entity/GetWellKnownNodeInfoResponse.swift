/// Response of the NodeInfo discovery endpoint (`/.well-known/nodeinfo`).
/// - SeeAlso: https://nodeinfo.diaspora.software/
public struct GetWellKnownNodeInfoResponse: Codable, Sendable {
    public let links: [NodeInfoLink]
}

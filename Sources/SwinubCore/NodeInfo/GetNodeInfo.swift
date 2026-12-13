import HTTPTypes

/// Fetches a server's NodeInfo document.
/// - SeeAlso: https://nodeinfo.diaspora.software/
public struct GetNodeInfo: HTTPEndpointRequest, Sendable {
    public typealias Response = NodeInfo
    public typealias AuthorizationValue = Never

    public init(link: NodeInfoLink) {
        self.link = link
    }

    let link: NodeInfoLink

    public var host: String { link.href.host() ?? "" }
    public var path: String { link.href.path() }
    public let method: HTTPRequest.Method = .get
}

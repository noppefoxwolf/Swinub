import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// A request that opens a streaming (WebSocket) connection.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public protocol StreamingEndpointRequest: EndpointRequest {
    func makeURLRequest() throws -> URLRequest
}

extension StreamingEndpointRequest {
    public var scheme: String { "wss" }
}

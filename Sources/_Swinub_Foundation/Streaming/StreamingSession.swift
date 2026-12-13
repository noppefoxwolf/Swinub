import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

/// Transport abstraction for streaming (WebSocket) connections.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public protocol StreamingSession: Sendable {
    func webSocketTask<T: StreamingEndpointRequest>(
        for request: T
    ) throws -> WebSocketTask<T.Response>
}

extension URLSession: StreamingSession {
    public func webSocketTask<T: StreamingEndpointRequest>(for request: T) throws -> WebSocketTask<
        T.Response
    > {
        let urlRequest = try request.makeURLRequest()
        let webSocketTask = webSocketTask(with: urlRequest)
        return WebSocketTask(webSocketTask, request: request)
    }
}

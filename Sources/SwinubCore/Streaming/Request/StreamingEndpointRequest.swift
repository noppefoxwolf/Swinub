import Foundation
import HTTPTypes

/// A request that opens a streaming (WebSocket) connection.
///
/// Core only describes the connection target: ``EndpointRequest/url``,
/// ``EndpointRequest/queryItems``, and ``headerFields``. Converting that
/// description into a transport-specific request (for example a
/// `URLRequest`) is the transport layer's job.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public protocol StreamingEndpointRequest: EndpointRequest {
    /// Headers to send with the connection request, including
    /// `Authorization: Bearer <token>` when the request is authorized.
    var headerFields: HTTPFields { get }
}

extension StreamingEndpointRequest {
    public var scheme: String { "wss" }
}

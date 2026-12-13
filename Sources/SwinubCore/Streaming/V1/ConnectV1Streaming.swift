import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public struct ConnectV1Streaming: StreamingEndpointRequest {
    public typealias Response = StreamingMessage

    public let stream: StreamingStreamQuery?
    private let explicitHost: String?
    public var authorization: Authorization?
    public var host: String { explicitHost ?? authorization?.host ?? "" }
    public let path: String = "/api/v1/streaming"

    public var queryItems: [URLQueryItem] {
        // Authentication goes in the Authorization header (see
        // StreamingEndpointRequest.headerFields), not in the query, so the
        // token does not end up in request URLs and logs.
        guard let stream else { return [] }
        var items = [
            URLQueryItem(name: "stream", value: stream.kind.rawValue)
        ]
        if let name = stream.queryItem?.name, let value = stream.queryItem?.value {
            let item = URLQueryItem(name: name, value: value)
            items.append(item)
        }
        return items
    }

    public var body: EndpointRequestBody? { nil }

    /// Connects to an explicit streaming host (such as the value from
    /// `InstanceV2.configuration.urls.streaming`). The explicit host is
    /// preserved even when `authorization` carries a different API host.
    public init(
        host: String,
        authorization: Authorization? = nil,
        stream: StreamingStreamQuery? = nil
    ) {
        self.explicitHost = host
        self.authorization = authorization
        self.stream = stream
    }

    /// Connects to the streaming endpoint using the host from `authorization`.
    public init(
        authorization: Authorization,
        stream: StreamingStreamQuery? = nil
    ) {
        self.explicitHost = nil
        self.authorization = authorization
        self.stream = stream
    }

    /// Connects to a single stream on the given host.
    public init(stream: StreamingStreamQuery, host: String) {
        self.explicitHost = host
        self.authorization = nil
        self.stream = stream
    }
}

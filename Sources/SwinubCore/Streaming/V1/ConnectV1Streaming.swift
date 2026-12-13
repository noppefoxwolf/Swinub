import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public struct ConnectV1Streaming: StreamingEndpointRequest {
    public typealias Response = StreamingMessage

    let stream: StreamingStreamQuery
    private let fallbackHost: String
    public var authorization: Authorization?
    public var host: String { authorization?.host ?? fallbackHost }
    public let path: String = "/api/v1/streaming"

    public var queryItems: [URLQueryItem] {
        // Authentication goes in the Authorization header (see
        // StreamingEndpointRequest.headerFields), not in the query, so the
        // token does not end up in request URLs and logs.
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

    public init(stream: StreamingStreamQuery, host: String) {
        self.fallbackHost = host
        self.stream = stream
    }
}

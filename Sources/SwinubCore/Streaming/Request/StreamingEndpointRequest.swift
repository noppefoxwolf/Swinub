import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public protocol StreamingEndpointRequest: EndpointRequest {
    func makeURLRequest() throws -> URLRequest
}

extension StreamingEndpointRequest {
    public var scheme: String { "wss" }
}

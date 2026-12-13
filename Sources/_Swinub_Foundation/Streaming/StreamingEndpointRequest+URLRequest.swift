import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

extension StreamingEndpointRequest {
    /// Builds the `URLRequest` for this streaming connection, combining the
    /// URL and query items with the header fields defined in Core.
    public func makeURLRequest() throws -> URLRequest {
        var url = try self.url
        if !queryItems.isEmpty {
            url.append(queryItems: queryItems)
        }
        var urlRequest = URLRequest(url: url)
        for field in headerFields {
            urlRequest.setValue(field.value, forHTTPHeaderField: field.name.rawName)
        }
        return urlRequest
    }
}

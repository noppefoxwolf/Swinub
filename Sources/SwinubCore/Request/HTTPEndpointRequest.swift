import Foundation
import HTTPTypes

/// An endpoint request sent over HTTP.
public protocol HTTPEndpointRequest: EndpointRequest {
    var method: HTTPRequest.Method { get }
    func makeHTTPRequest() async throws -> (HTTPRequest, Data)
}

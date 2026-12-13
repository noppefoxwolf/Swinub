import Foundation
import HTTPTypes

/// Transport abstraction that sends endpoint requests.
public protocol Session: Sendable {
    func response<T: HTTPEndpointRequest>(
        for request: T
    ) async throws -> (response: T.Response, httpResponse: HTTPResponse)
}

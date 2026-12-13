import Foundation
import HTTPTypes

public protocol Session: Sendable {
    func response<T: HTTPEndpointRequest>(
        for request: T
    ) async throws -> (response: T.Response, httpResponse: HTTPResponse)
}

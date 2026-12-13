import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import HTTPTypes
import HTTPTypesFoundation
import SwinubCore

extension URLSession: EndpointSession {
    public func response<T: HTTPEndpointRequest>(
        for request: T
    ) async throws -> (response: T.Response, httpResponse: HTTPResponse) {
        let (httpRequest, data) = try await request.makeHTTPRequest()

        let (responseData, httpResponse): (Data, HTTPResponse)
        // Branch on the body, not the method: some DELETE endpoints carry a
        // JSON body, and data(for:) would silently drop it.
        if shouldUploadBody(data) {
            (responseData, httpResponse) = try await self.upload(for: httpRequest, from: data)
        } else {
            (responseData, httpResponse) = try await self.data(for: httpRequest)
        }

        return try decodeTransportResponse(
            for: request,
            data: responseData,
            httpResponse: httpResponse
        )
    }
}

/// Turns a completed transport response into the endpoint's `Response`,
/// or throws `SwinubError` wrapping the server/decoding error.
///
/// Split out of `URLSession.response(for:)` so the status/body handling
/// (including empty-body `EmptyResponse` endpoints) is testable without
/// stubbing `URLSession`, which is not reliably available on Linux.
func decodeTransportResponse<T: HTTPEndpointRequest>(
    for request: T,
    data responseData: Data,
    httpResponse: HTTPResponse
) throws -> (response: T.Response, httpResponse: HTTPResponse) {
    do {
        switch httpResponse.status.kind {
        case .successful:
            let response = try request.decode(responseData)
            return (response, httpResponse)
        default:
            switch httpResponse.headerFields[.contentType] {
            case let .some(contentType) where contentType.contains("text/html"):
                #if canImport(Darwin)
                let errorDescription = String(
                    localized: "Service Unavailable",
                    bundle: .module
                )
                #else
                let errorDescription = "Service Unavailable"
                #endif
                throw MessageError(errorDescription: errorDescription)
            case let .some(contentType) where contentType.contains("text/plain"):
                let errorDescription = String(data: responseData, encoding: .utf8)
                throw MessageError(errorDescription: errorDescription)
            default:
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                decoder.dateDecodingStrategy = .iso8601WithOptionalFractionalSeconds
                throw try decoder.decode(MastodonError.self, from: responseData)
            }
        }
    } catch {
        throw SwinubError(error: error, httpResponse: httpResponse)
    }
}

/// Whether the request body must be sent with an upload task.
///
/// `URLSession.data(for:)` does not send a body, so any non-empty body —
/// including one on a DELETE request — needs `upload(for:from:)`.
func shouldUploadBody(_ data: Data) -> Bool {
    !data.isEmpty
}

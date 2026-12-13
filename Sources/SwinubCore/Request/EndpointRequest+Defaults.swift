import Foundation
import HTTPTypes

extension EndpointRequest {
    public var url: URL {
        get throws {
            let relativeToURL = URL(string: "\(scheme)://\(host)")
            let url = relativeToURL.map({ URL(string: path, relativeTo: $0) }).flatMap({ $0 })
            guard let url else {
                throw MessageError(
                    errorDescription: "Can not convert URL from \(scheme)://\(host)"
                )
            }
            return url
        }
    }

    public func decode(_ data: Data) throws -> Response {
        // Some servers answer empty-body endpoints with 204 and no body at
        // all instead of `{}`. Normalize that here, in the one decode path
        // every transport goes through, so `EmptyResponse` endpoints do not
        // fail on a successful response. Other response types keep failing:
        // an empty body carries none of their fields.
        let data = data.allSatisfy({ $0 == 0x20 || $0 == 0x09 || $0 == 0x0A || $0 == 0x0D })
            && Response.self == EmptyResponse.self
            ? Data("{}".utf8)
            : data
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601WithOptionalFractionalSeconds
        return try decoder.decode(Response.self, from: data)
    }
}

extension EndpointRequest where AuthorizationValue == Never {
    public var authorization: Never { fatalError() }
}

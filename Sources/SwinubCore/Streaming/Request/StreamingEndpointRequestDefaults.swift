import Foundation
import HTTPTypes

extension StreamingEndpointRequest {
    public var headerFields: HTTPFields { HTTPFields() }

    func makeHeaderFields(authorization: Authorization?) -> HTTPFields {
        var headerFields = HTTPFields()
        if let authorization {
            headerFields[.authorization] = "Bearer \(authorization.accessToken)"
            headerFields[.userAgent] = authorization.userAgent
        }
        return headerFields
    }
}

extension StreamingEndpointRequest where AuthorizationValue == Authorization {
    public var headerFields: HTTPFields {
        makeHeaderFields(authorization: authorization)
    }
}

extension StreamingEndpointRequest where AuthorizationValue == Authorization? {
    public var headerFields: HTTPFields {
        makeHeaderFields(authorization: authorization)
    }
}

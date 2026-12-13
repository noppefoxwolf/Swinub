import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#get-v1
public struct GetV1Filters: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterV1]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/filters" }
}

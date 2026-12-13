import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#get
public struct GetV2Filters: HTTPEndpointRequest, Sendable {
    public typealias Response = [Filter]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization

    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters" }
    public let method: HTTPRequest.Method = .get
}

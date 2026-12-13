import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/lists/#get
public struct GetV1Lists: HTTPEndpointRequest, Sendable {
    public typealias Response = [List]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/lists" }
}

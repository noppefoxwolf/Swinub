import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#get-one
public struct GetV2Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = Filter

    public init(id: String, authorization: Authorization) {
        self.authorization = authorization
        self.filterID = id
    }
    public let authorization: Authorization
    let filterID: String

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)" }
    public let method: HTTPRequest.Method = .get
}

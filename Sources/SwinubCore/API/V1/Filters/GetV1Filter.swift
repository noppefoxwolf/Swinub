import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#get-one-v1
public struct GetV1Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterV1

    public init(id: String, authorization: Authorization) {
        self.authorization = authorization
        self.filterID = id
    }
    public let authorization: Authorization
    let filterID: String
    public var host: String { authorization.host }
    public var path: String { "/api/v1/filters/\(filterID)" }
    public let method: HTTPRequest.Method = .get
}

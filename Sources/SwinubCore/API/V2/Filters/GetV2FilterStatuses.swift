import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-get
public struct GetV2FilterStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterStatus]

    public init(id: String, authorization: Authorization) {
        self.authorization = authorization
        self.filterID = id
    }

    public let authorization: Authorization
    public let filterID: String
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/statuses" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-get
public struct GetV2FiltersStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterStatus]

    public init(authorization: Authorization, filterID: String) {
        self.authorization = authorization
        self.filterID = filterID
    }

    public let authorization: Authorization
    public let filterID: String
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/statuses" }
    public let method: HTTPRequest.Method = .get
}

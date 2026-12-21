import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-get
public struct GetV2FilterStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterStatus]

    public init(id: Filter.ID, authorization: Authorization) {
        self.authorization = authorization
        self.id = id
    }

    public let authorization: Authorization
    public let id: Filter.ID
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(id)/statuses" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-remove
public struct DeleteV2FilterStatus: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV2FiltersStatusesResponse

    public init(id: FilterStatus.ID, authorization: Authorization) {
        self.authorization = authorization
        self.filterStatusID = id
    }

    public let authorization: Authorization
    public let filterStatusID: FilterStatus.ID
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/statuses/\(filterStatusID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#statuses-remove
public struct DeleteV2FiltersStatusesResponse: Codable, Sendable {}

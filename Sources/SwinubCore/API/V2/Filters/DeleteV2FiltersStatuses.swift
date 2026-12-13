import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-remove
public struct DeleteV2FiltersStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV2FiltersStatusesResponse

    public init(authorization: Authorization, filterStatusID: FilterStatus.ID) {
        self.authorization = authorization
        self.filterStatusID = filterStatusID
    }

    public let authorization: Authorization
    public let filterStatusID: FilterStatus.ID
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/statuses/\(filterStatusID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#statuses-remove
public struct DeleteV2FiltersStatusesResponse: Codable, Sendable {}

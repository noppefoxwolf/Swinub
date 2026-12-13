import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#statuses-add
public struct PostV2FiltersStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterStatus

    public init(authorization: Authorization, filterID: String, statusID: Status.ID) {
        self.authorization = authorization
        self.filterID = filterID
        self.statusID = statusID
    }

    public let authorization: Authorization
    public let filterID: String
    public let statusID: Status.ID
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/statuses" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        .jsonObject(["status_id": statusID.rawValue])
    }
}

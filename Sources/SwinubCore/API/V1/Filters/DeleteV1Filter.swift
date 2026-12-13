import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete-v1
public struct DeleteV1Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1FilterResponse

    public init(
        authorization: Authorization,
        filterID: String
    ) {
        self.authorization = authorization
        self.filterID = filterID
    }
    public let authorization: Authorization
    public let filterID: String
    public var authority: String { authorization.host }
    public var path: String { "/api/v1/filters/\(filterID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete-v1
public struct DeleteV1FilterResponse: Codable, Sendable {}

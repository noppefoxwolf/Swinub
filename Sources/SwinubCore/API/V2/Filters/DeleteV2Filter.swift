import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete
public struct DeleteV2Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV2FilterResponse

    public init(
        id: String,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.filterID = id
    }
    public let authorization: Authorization
    public let filterID: String

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete
public struct DeleteV2FilterResponse: Codable, Sendable {}

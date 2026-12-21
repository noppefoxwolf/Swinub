import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete-v1
public struct DeleteV1Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = EmptyResponse

    public init(
        id: FilterV1.ID,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.id = id
    }
    public let authorization: Authorization
    public let id: FilterV1.ID
    public var host: String { authorization.host }
    public var path: String { "/api/v1/filters/\(id)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete-v1

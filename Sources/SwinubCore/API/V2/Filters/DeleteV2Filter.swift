import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete
public struct DeleteV2Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = EmptyResponse

    public init(
        id: Filter.ID,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.id = id
    }
    public let authorization: Authorization
    public let id: Filter.ID

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(id)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#delete

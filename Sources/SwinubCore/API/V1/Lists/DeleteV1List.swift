import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#delete
public struct DeleteV1List: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1ListResponse

    public init(id: List.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: List.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/lists/\(id)" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/lists/#delete
public struct DeleteV1ListResponse: Codable, Sendable {}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/statuses/#delete
public struct DeleteV1Statuses: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1StatusesResponse

    public init(id: Status.ID, authorization: Authorization) {
        self.authorization = authorization
        self.statusID = id
    }
    public let authorization: Authorization
    public let statusID: Status.ID
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/statuses/\(statusID)" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/statuses/#delete
public struct DeleteV1StatusesResponse: Codable, Sendable {}

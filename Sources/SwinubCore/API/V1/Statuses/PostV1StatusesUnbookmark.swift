import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/statuses/#unbookmark
public struct PostV1StatusesUnbookmark: HTTPEndpointRequest, Sendable {
    public typealias Response = Status

    public init(id: Status.ID, authorization: Authorization) {
        self.authorization = authorization
        self.statusID = id
    }
    public let authorization: Authorization
    public let statusID: Status.ID
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/statuses/\(statusID)/unbookmark" }
}

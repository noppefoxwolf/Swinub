import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/statuses/#history
public struct GetV1StatusesHistory: HTTPEndpointRequest, Sendable {
    public typealias Response = [StatusEdit]
    public typealias AuthorizationValue = Authorization?

    public init(id: Status.ID, host: String, authorization: Authorization? = nil) {
        self.statusID = id
        self.host = host
        self.authorization = authorization
    }

    public let statusID: Status.ID
    public let host: String
    public let authorization: Authorization?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(statusID)/history" }
}

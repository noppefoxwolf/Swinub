import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/statuses/#history
public struct GetV1StatusesHistory: HTTPEndpointRequest, Sendable {
    public typealias Response = [StatusEdit]
    public typealias AuthorizationType = Authorization?

    public init(id: Status.ID, host: String, authorization: Authorization? = nil) {
        self.statusID = id
        self.host = host
        self.authorization = authorization
    }

    public let statusID: Status.ID
    public let host: String
    public var authorization: Authorization?
    public var authority: String { host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(statusID)/history" }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/polls/#get
public struct GetV1Polls: HTTPEndpointRequest, Sendable {
    public typealias Response = Poll

    public init(id: Poll.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Poll.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/polls/\(id)" }
}

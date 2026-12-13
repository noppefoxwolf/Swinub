import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#get-one
public struct GetV1List: HTTPEndpointRequest, Sendable {
    public typealias Response = List

    public init(id: List.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: List.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/lists/\(id)" }
}

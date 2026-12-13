import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/statuses/#context
public struct GetV1StatusesContext: HTTPEndpointRequest, Sendable {
    public typealias Response = StatusContext

    public init(id: Status.ID, authorization: Authorization) {
        self.authorization = authorization
        self.statusID = id
    }
    public let authorization: Authorization
    public let statusID: Status.ID
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(statusID)/context" }
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Context/
public struct StatusContext: Codable, Sendable {
    public let ancestors: [Status]
    public let descendants: [Status]
}

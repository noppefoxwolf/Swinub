import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/statuses/#quotes
public struct GetV1StatusesQuotes: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(id: Status.ID, authorization: Authorization) {
        self.statusID = id
        self.authorization = authorization
    }

    public let statusID: Status.ID
    public let authorization: Authorization
    public var maxID: Status.ID?
    public var sinceID: Status.ID?
    public var limit: Int?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(statusID)/quotes" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID.rawValue)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID.rawValue)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        return items
    }
}

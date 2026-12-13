import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/statuses/mentioned_by_accounts_controller.rb
public struct GetV1StatusesMentionedBy: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        id: Status.ID,
        maxID: String? = nil,
        sinceID: String? = nil,
        limit: Int? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.maxID = maxID
        self.sinceID = sinceID
        self.limit = limit
        self.authorization = authorization
    }

    public let id: Status.ID
    public let maxID: String?
    public let sinceID: String?
    public let limit: Int?
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/statuses/\(id)/mentioned_by" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        return items
    }
}

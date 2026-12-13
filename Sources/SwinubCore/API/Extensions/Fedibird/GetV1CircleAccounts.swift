import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/circles/accounts_controller.rb
public struct GetV1CircleAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        id: Circle.ID,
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

    public let id: Circle.ID
    public let maxID: String?
    public let sinceID: String?
    public let limit: Int?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/circles/\(id)/accounts" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        return items
    }
}

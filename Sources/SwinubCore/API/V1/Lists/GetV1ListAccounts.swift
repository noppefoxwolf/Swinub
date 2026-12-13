import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#accounts
public struct GetV1ListAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        authorization: Authorization,
        listID: String,
        maxID: Account.ID? = nil,
        sinceID: Account.ID? = nil,
        minID: Account.ID? = nil,
        limit: Int? = nil
    ) {
        self.authorization = authorization
        self.listID = listID
        self.maxID = maxID
        self.sinceID = sinceID
        self.minID = minID
        self.limit = limit
    }

    public let authorization: Authorization
    public let listID: String
    public let maxID: Account.ID?
    public let sinceID: Account.ID?
    public let minID: Account.ID?
    public let limit: Int?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/lists/\(listID)/accounts" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID {
            items.append(URLQueryItem(name: "max_id", value: maxID.rawValue))
        }
        if let sinceID {
            items.append(URLQueryItem(name: "since_id", value: sinceID.rawValue))
        }
        if let minID {
            items.append(URLQueryItem(name: "min_id", value: minID.rawValue))
        }
        if let limit {
            items.append(URLQueryItem(name: "limit", value: String(limit)))
        }
        return items
    }
}

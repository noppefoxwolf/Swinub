import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/search/#v2
public struct GetV2Search: HTTPEndpointRequest, Sendable {
    public typealias Response = SearchResults

    public enum SearchType: String, Sendable {
        case accounts
        case hashtags
        case statuses
    }

    public init(
        query: String,
        type: SearchType? = nil,
        resolve: Bool? = nil,
        following: Bool? = nil,
        accountID: Account.ID? = nil,
        excludeUnreviewed: Bool? = nil,
        maxID: String? = nil,
        minID: String? = nil,
        sinceID: String? = nil,
        limit: Int? = nil,
        offset: Int? = nil,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.query = query
        self.type = type
        self.resolve = resolve
        self.following = following
        self.accountID = accountID
        self.excludeUnreviewed = excludeUnreviewed
        self.maxID = maxID
        self.minID = minID
        self.sinceID = sinceID
        self.limit = limit
        self.offset = offset
    }

    public let authorization: Authorization
    public let query: String
    public let type: SearchType?
    public let resolve: Bool?
    public let following: Bool?
    public let accountID: Account.ID?
    public let excludeUnreviewed: Bool?
    public let maxID: String?
    public let minID: String?
    public let sinceID: String?
    public let limit: Int?
    public let offset: Int?
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v2/search" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = [URLQueryItem(name: "q", value: query)]
        if let type { items.append(URLQueryItem(name: "type", value: type.rawValue)) }
        if let resolve { items.append(URLQueryItem(name: "resolve", value: String(resolve))) }
        if let following { items.append(URLQueryItem(name: "following", value: String(following))) }
        if let accountID { items.append(URLQueryItem(name: "account_id", value: accountID.rawValue)) }
        if let excludeUnreviewed {
            items.append(URLQueryItem(name: "exclude_unreviewed", value: String(excludeUnreviewed)))
        }
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID)) }
        if let minID { items.append(URLQueryItem(name: "min_id", value: minID)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        if let offset { items.append(URLQueryItem(name: "offset", value: String(offset))) }
        return items
    }
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/notifications/#unread-count
public struct GetV1NotificationsUnreadCount: HTTPEndpointRequest, Sendable {
    public typealias Response = NotificationUnreadCount

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var limit: Int?
    public var types: [String]?
    public var excludeTypes: [String]?
    public var accountID: Account.ID?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/notifications/unread_count" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        items += (types ?? []).map { URLQueryItem(name: "types[]", value: $0) }
        items += (excludeTypes ?? []).map { URLQueryItem(name: "exclude_types[]", value: $0) }
        if let accountID { items.append(URLQueryItem(name: "account_id", value: accountID.rawValue)) }
        return items
    }
}

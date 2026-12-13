import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/grouped_notifications/#get-grouped
public struct GetV2Notifications: HTTPEndpointRequest, Sendable {
    public typealias Response = GroupedNotificationsResults

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var maxID: Notification.ID?
    public var sinceID: Notification.ID?
    public var minID: Notification.ID?
    public var limit: Int?
    public var types: [String]?
    public var excludeTypes: [String]?
    public var accountID: Account.ID?
    public var expandAccounts: ExpandAccounts?
    public var groupedTypes: [String]?
    public var includeFiltered: Bool?
    /// Set to an empty array to request all available fallback representations.
    public var supportedTypes: [String]?

    public enum ExpandAccounts: String, Sendable {
        case full
        case partialAvatars = "partial_avatars"
    }

    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v2/notifications" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID.rawValue)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID.rawValue)) }
        if let minID { items.append(URLQueryItem(name: "min_id", value: minID.rawValue)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        items += (types ?? []).map { URLQueryItem(name: "types[]", value: $0) }
        items += (excludeTypes ?? []).map { URLQueryItem(name: "exclude_types[]", value: $0) }
        if let accountID { items.append(URLQueryItem(name: "account_id", value: accountID.rawValue)) }
        if let expandAccounts { items.append(URLQueryItem(name: "expand_accounts", value: expandAccounts.rawValue)) }
        items += (groupedTypes ?? []).map { URLQueryItem(name: "grouped_types[]", value: $0) }
        if let includeFiltered { items.append(URLQueryItem(name: "include_filtered", value: String(includeFiltered))) }
        if let supportedTypes {
            items += (supportedTypes.isEmpty ? [""] : supportedTypes).map {
                URLQueryItem(name: "supported_types[]", value: $0)
            }
        }
        return items
    }
}

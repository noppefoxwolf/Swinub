import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#statuses
public struct GetV1AccountsStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }
    public let accountID: Account.ID
    public let authorization: Authorization
    public var sinceID: Status.ID? = nil
    public var nextCursor: NextCursor? = nil
    public var previousCursor: PreviousCursor? = nil
    public var limit: Int = 20
    public var pinned: Bool = false
    public var onlyMedia: Bool = false

    public var path: String { "/api/v1/accounts/\(accountID)/statuses" }
    public let method: HTTPRequest.Method = .get
    public var host: String { authorization.host }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let sinceID = sinceID?.rawValue {
            items.append(URLQueryItem(name: "since_id", value: sinceID))
        }
        if let maxID = nextCursor?.maxID {
            items.append(URLQueryItem(name: "max_id", value: maxID))
        }
        if let minID = previousCursor?.minID {
            items.append(URLQueryItem(name: "min_id", value: minID))
        }
        items.append(URLQueryItem(name: "limit", value: String(limit)))
        if pinned {
            items.append(URLQueryItem(name: "pinned", value: "true"))
        }
        if onlyMedia {
            items.append(URLQueryItem(name: "only_media", value: "true"))
        }
        return items
    }
}

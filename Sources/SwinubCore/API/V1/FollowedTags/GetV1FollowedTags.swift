import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/followed_tags/
public struct GetV1FollowedTags: HTTPEndpointRequest, Sendable {
    public typealias Response = [Tag]

    public init(
        authorization: Authorization,
        maxID: String? = nil,
        sinceID: String? = nil,
        minID: String? = nil,
        limit: Int? = nil
    ) {
        self.authorization = authorization
        self.maxID = maxID
        self.sinceID = sinceID
        self.minID = minID
        self.limit = limit
    }

    public let authorization: Authorization
    public let maxID: String?
    public let sinceID: String?
    public let minID: String?
    public let limit: Int?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/followed_tags" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID {
            items.append(URLQueryItem(name: "max_id", value: maxID))
        }
        if let sinceID {
            items.append(URLQueryItem(name: "since_id", value: sinceID))
        }
        if let minID {
            items.append(URLQueryItem(name: "min_id", value: minID))
        }
        if let limit {
            items.append(URLQueryItem(name: "limit", value: String(limit)))
        }
        return items
    }
}

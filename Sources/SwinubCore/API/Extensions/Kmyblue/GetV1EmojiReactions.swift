import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/絵文字リアクションAPI
public struct GetV1EmojiReactions: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(maxID: String? = nil, sinceID: String? = nil, limit: Int? = nil, authorization: Authorization) {
        self.maxID = maxID
        self.sinceID = sinceID
        self.limit = limit
        self.authorization = authorization
    }

    public let maxID: String?
    public let sinceID: String?
    public let limit: Int?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/emoji_reactions" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        return items
    }
}

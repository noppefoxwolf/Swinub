import Foundation
import HTTPTypes

/// Fedibird / Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/emoji_reactions_controller.rb
public struct GetV1EmojiReactions: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(
        maxID: String? = nil,
        sinceID: String? = nil,
        minID: String? = nil,
        limit: Int? = nil,
        onlyMedia: Bool? = nil,
        authorization: Authorization
    ) {
        self.maxID = maxID
        self.sinceID = sinceID
        self.minID = minID
        self.limit = limit
        self.onlyMedia = onlyMedia
        self.authorization = authorization
    }

    public let maxID: String?
    public let sinceID: String?
    public let minID: String?
    public let limit: Int?
    public let onlyMedia: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/emoji_reactions" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID)) }
        if let minID { items.append(URLQueryItem(name: "min_id", value: minID)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        if let onlyMedia { items.append(URLQueryItem(name: "only_media", value: String(onlyMedia))) }
        return items
    }
}

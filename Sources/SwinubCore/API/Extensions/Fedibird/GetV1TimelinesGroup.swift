import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/timelines/group_controller.rb
public struct GetV1TimelinesGroup: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(
        id: Account.ID,
        maxID: Status.ID? = nil,
        sinceID: Status.ID? = nil,
        minID: Status.ID? = nil,
        limit: Int? = nil,
        onlyMedia: Bool? = nil,
        tagged: String? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.maxID = maxID
        self.sinceID = sinceID
        self.minID = minID
        self.limit = limit
        self.onlyMedia = onlyMedia
        self.tagged = tagged
        self.authorization = authorization
    }

    public let id: Account.ID
    public let maxID: Status.ID?
    public let sinceID: Status.ID?
    public let minID: Status.ID?
    public let limit: Int?
    public let onlyMedia: Bool?
    public let tagged: String?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/timelines/group/\(id)" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let maxID { items.append(URLQueryItem(name: "max_id", value: maxID.rawValue)) }
        if let sinceID { items.append(URLQueryItem(name: "since_id", value: sinceID.rawValue)) }
        if let minID { items.append(URLQueryItem(name: "min_id", value: minID.rawValue)) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        if let onlyMedia { items.append(URLQueryItem(name: "only_media", value: String(onlyMedia))) }
        if let tagged { items.append(URLQueryItem(name: "tagged", value: tagged)) }
        return items
    }
}

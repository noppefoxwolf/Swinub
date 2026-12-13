import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct PutV1Antenna: HTTPEndpointRequest, Sendable {
    public typealias Response = Antenna

    public init(id: Antenna.ID, title: String? = nil, listID: List.ID? = nil, insertFeeds: Bool? = nil, stl: Bool? = nil, ltl: Bool? = nil, withMediaOnly: Bool? = nil, ignoreReblog: Bool? = nil, favourite: Bool? = nil, authorization: Authorization) {
        self.id = id
        self.title = title
        self.listID = listID
        self.insertFeeds = insertFeeds
        self.stl = stl
        self.ltl = ltl
        self.withMediaOnly = withMediaOnly
        self.ignoreReblog = ignoreReblog
        self.favourite = favourite
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let title: String?
    public let listID: List.ID?
    public let insertFeeds: Bool?
    public let stl: Bool?
    public let ltl: Bool?
    public let withMediaOnly: Bool?
    public let ignoreReblog: Bool?
    public let favourite: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/antennas/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let title { json["title"] = title }
        if let insertFeeds { json["insert_feeds"] = insertFeeds }
        if let stl { json["stl"] = stl }
        if let ltl { json["ltl"] = ltl }
        if let withMediaOnly { json["with_media_only"] = withMediaOnly }
        if let ignoreReblog { json["ignore_reblog"] = ignoreReblog }
        if let favourite { json["favourite"] = favourite }
        if let listID { json["list_id"] = listID.rawValue }
        return .jsonObject(json)
    }
}

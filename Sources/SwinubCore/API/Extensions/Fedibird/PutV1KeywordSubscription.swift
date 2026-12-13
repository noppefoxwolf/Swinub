import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/keyword_subscribes_controller.rb
public struct PutV1KeywordSubscription: HTTPEndpointRequest, Sendable {
    public typealias Response = KeywordSubscription

    public init(
        id: KeywordSubscription.ID,
        name: String? = nil,
        keyword: String,
        excludeKeyword: String? = nil,
        ignoreCase: Bool? = nil,
        regexp: Bool? = nil,
        ignoreBlock: Bool? = nil,
        mediaOnly: Bool? = nil,
        disabled: Bool? = nil,
        listID: List.ID? = nil,
        matchHashtags: Bool? = nil,
        matchURLs: Bool? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.name = name
        self.keyword = keyword
        self.excludeKeyword = excludeKeyword
        self.ignoreCase = ignoreCase
        self.regexp = regexp
        self.ignoreBlock = ignoreBlock
        self.mediaOnly = mediaOnly
        self.disabled = disabled
        self.listID = listID
        self.matchHashtags = matchHashtags
        self.matchURLs = matchURLs
        self.authorization = authorization
    }

    public let id: KeywordSubscription.ID
    public let name: String?
    public let keyword: String
    public let excludeKeyword: String?
    public let ignoreCase: Bool?
    public let regexp: Bool?
    public let ignoreBlock: Bool?
    public let mediaOnly: Bool?
    public let disabled: Bool?
    public let listID: List.ID?
    public let matchHashtags: Bool?
    public let matchURLs: Bool?
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/keyword_subscribes/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let name {
            json["name"] = name
        }
        json["keyword"] = keyword
        if let excludeKeyword {
            json["exclude_keyword"] = excludeKeyword
        }
        if let ignoreCase {
            json["ignoreCase"] = ignoreCase
        }
        if let regexp {
            json["regexp"] = regexp
        }
        if let ignoreBlock {
            json["ignore_block"] = ignoreBlock
        }
        if let mediaOnly {
            json["media_only"] = mediaOnly
        }
        if let disabled {
            json["disabled"] = disabled
        }
        if let listID {
            json["list_id"] = listID.rawValue
        }
        if let matchHashtags {
            json["match_hashtags"] = matchHashtags
        }
        if let matchURLs {
            json["match_urls"] = matchURLs
        }
        return .jsonObject(json)
    }
}

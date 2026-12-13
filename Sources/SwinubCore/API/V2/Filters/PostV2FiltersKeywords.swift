import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-create
public struct PostV2FiltersKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(
        authorization: Authorization,
        filterID: String,
        keywordsAttribute: KeywordsAttribute
    ) {
        self.authorization = authorization
        self.filterID = filterID
        self.keywordsAttribute = keywordsAttribute
    }
    public let authorization: Authorization
    let filterID: String
    let keywordsAttribute: KeywordsAttribute

    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/keywords" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        .jsonObject([
            "keyword": keywordsAttribute.keyword,
            "whole_word": keywordsAttribute.wholeWord,
        ])
    }
}

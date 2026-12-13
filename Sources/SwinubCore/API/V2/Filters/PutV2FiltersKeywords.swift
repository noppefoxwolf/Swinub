import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-update
public struct PutV2FiltersKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(
        authorization: Authorization,
        keywordID: FilterKeyword.ID,
        keywordsAttribute: KeywordsAttribute
    ) {
        self.authorization = authorization
        self.keywordID = keywordID
        self.keywordsAttribute = keywordsAttribute
    }

    public let authorization: Authorization
    public let keywordID: FilterKeyword.ID
    public let keywordsAttribute: KeywordsAttribute
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .put
    public var body: EndpointRequestBody? {
        .jsonObject([
            "keyword": keywordsAttribute.keyword,
            "whole_word": keywordsAttribute.wholeWord,
        ])
    }
}

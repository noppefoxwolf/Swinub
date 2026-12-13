import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-update
public struct PutV2FilterKeyword: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(
        id: FilterKeyword.ID,
        keyword: FilterKeywordInput,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.keywordID = id
        self.keyword = keyword
    }

    public let authorization: Authorization
    public let keywordID: FilterKeyword.ID
    public let keyword: FilterKeywordInput
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .put
    public var body: EndpointRequestBody? {
        .jsonObject([
            "keyword": keyword.keyword,
            "whole_word": keyword.wholeWord,
        ])
    }
}

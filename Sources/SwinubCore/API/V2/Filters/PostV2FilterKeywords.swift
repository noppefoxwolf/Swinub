import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-create
public struct PostV2FilterKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(
        id: String,
        keyword: FilterKeywordInput,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.filterID = id
        self.keyword = keyword
    }
    public let authorization: Authorization
    let filterID: String
    let keyword: FilterKeywordInput

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/keywords" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        .jsonObject([
            "keyword": keyword.keyword,
            "whole_word": keyword.wholeWord,
        ])
    }
}

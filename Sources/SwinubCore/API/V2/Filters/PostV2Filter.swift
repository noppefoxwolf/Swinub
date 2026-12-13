import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#create
public struct PostV2Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = Filter

    public init(
        title: String,
        context: [FilterContext],
        filterAction: FilterAction,
        expiresIn: Int?,
        keywords: [FilterKeywordInput],
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.title = title
        self.context = context
        self.filterAction = filterAction
        self.expiresIn = expiresIn
        self.keywords = keywords
    }
    public let authorization: Authorization
    let title: String
    let context: [FilterContext]
    let filterAction: FilterAction
    let expiresIn: Int?
    let keywords: [FilterKeywordInput]

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        var jsonObject: [String: Any] = [
            "title": title,
            "context": context.map(\.rawValue),
            "filter_action": filterAction.rawValue,
            "keywords_attributes": keywords.map({ keywordsAttribute in
                [
                    "keyword": keywordsAttribute.keyword,
                    "whole_word": keywordsAttribute.wholeWord,
                ] as [String: Any]
            }),
        ]
        if let expiresIn {
            jsonObject["expires_in"] = String(expiresIn)
        }
        return .jsonObject(jsonObject)
    }
}

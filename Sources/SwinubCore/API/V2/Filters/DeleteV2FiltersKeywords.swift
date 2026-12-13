import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-delete
public struct DeleteV2FiltersKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV2FiltersKeywordsResponse

    public init(
        authorization: Authorization,
        keywordID: String
    ) {
        self.authorization = authorization
        self.keywordID = keywordID
    }
    public let authorization: Authorization
    let keywordID: String

    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-delete
public struct DeleteV2FiltersKeywordsResponse: Codable, Sendable {}

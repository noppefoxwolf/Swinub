import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-delete
public struct DeleteV2FilterKeyword: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV2FiltersKeywordsResponse

    public init(
        id: String,
        authorization: Authorization
    ) {
        self.authorization = authorization
        self.keywordID = id
    }
    public let authorization: Authorization
    let keywordID: String

    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .delete
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#keywords-delete
public struct DeleteV2FiltersKeywordsResponse: Codable, Sendable {}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/suggestions/#remove
public struct DeleteV1Suggestions: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1SuggestionsResponse

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/suggestions/\(accountID)" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/suggestions/#remove
public struct DeleteV1SuggestionsResponse: Codable, Sendable {}

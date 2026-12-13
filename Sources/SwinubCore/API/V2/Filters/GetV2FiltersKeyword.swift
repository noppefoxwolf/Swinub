import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-get-one
public struct GetV2FiltersKeyword: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(authorization: Authorization, keywordID: FilterKeyword.ID) {
        self.authorization = authorization
        self.keywordID = keywordID
    }

    public let authorization: Authorization
    public let keywordID: FilterKeyword.ID
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-get-one
public struct GetV2FilterKeyword: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterKeyword

    public init(id: FilterKeyword.ID, authorization: Authorization) {
        self.authorization = authorization
        self.keywordID = id
    }

    public let authorization: Authorization
    public let keywordID: FilterKeyword.ID
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/keywords/\(keywordID)" }
    public let method: HTTPRequest.Method = .get
}

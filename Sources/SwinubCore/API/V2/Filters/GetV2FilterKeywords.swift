import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-get
public struct GetV2FilterKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterKeyword]

    public init(id: String, authorization: Authorization) {
        self.authorization = authorization
        self.filterID = id
    }

    public let authorization: Authorization
    public let filterID: String
    public var host: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/keywords" }
    public let method: HTTPRequest.Method = .get
}

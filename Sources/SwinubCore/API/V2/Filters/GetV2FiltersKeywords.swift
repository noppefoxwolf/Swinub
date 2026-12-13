import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/filters/#keywords-get
public struct GetV2FiltersKeywords: HTTPEndpointRequest, Sendable {
    public typealias Response = [FilterKeyword]

    public init(authorization: Authorization, filterID: String) {
        self.authorization = authorization
        self.filterID = filterID
    }

    public let authorization: Authorization
    public let filterID: String
    public var authority: String { authorization.host }
    public var path: String { "/api/v2/filters/\(filterID)/keywords" }
    public let method: HTTPRequest.Method = .get
}

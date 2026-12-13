import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/suggestions/#get-v1
public struct GetV1Suggestions: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(authorization: Authorization, limit: Int? = nil) {
        self.authorization = authorization
        self.limit = limit
    }

    public let authorization: Authorization
    public let limit: Int?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/suggestions" }
    public var queryItems: [URLQueryItem] {
        guard let limit else { return [] }
        return [URLQueryItem(name: "limit", value: String(limit))]
    }
}

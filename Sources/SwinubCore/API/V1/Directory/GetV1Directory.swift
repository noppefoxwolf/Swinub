import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/directory/
public struct GetV1Directory: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]
    public typealias AuthorizationValue = Authorization?

    public enum Order: String, Sendable {
        case active
        case new
    }

    public init(
        host: String,
        offset: Int? = nil,
        limit: Int? = nil,
        order: Order? = nil,
        local: Bool? = nil,
        authorization: Authorization? = nil
    ) {
        self.host = host
        self.authorization = authorization
        self.offset = offset
        self.limit = limit
        self.order = order
        self.local = local
    }

    public let host: String
    public let authorization: Authorization?
    public let offset: Int?
    public let limit: Int?
    public let order: Order?
    public let local: Bool?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/directory" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let offset { items.append(URLQueryItem(name: "offset", value: String(offset))) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        if let order { items.append(URLQueryItem(name: "order", value: order.rawValue)) }
        if let local { items.append(URLQueryItem(name: "local", value: String(local))) }
        return items
    }
}

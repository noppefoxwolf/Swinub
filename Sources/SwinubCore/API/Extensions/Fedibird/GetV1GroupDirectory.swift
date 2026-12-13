import Foundation
import HTTPTypes

/// Fedibird extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/group_directories_controller.rb
public struct GetV1GroupDirectory: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(
        offset: Int? = nil,
        limit: Int? = nil,
        order: String? = nil,
        authorization: Authorization
    ) {
        self.offset = offset
        self.limit = limit
        self.order = order
        self.authorization = authorization
    }

    public let offset: Int?
    public let limit: Int?
    public let order: String?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/group_directory" }
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let offset { items.append(URLQueryItem(name: "offset", value: String(offset))) }
        if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
        if let order { items.append(URLQueryItem(name: "order", value: order)) }
        return items
    }
}

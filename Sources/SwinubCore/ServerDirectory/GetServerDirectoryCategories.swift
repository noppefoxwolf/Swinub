import Foundation
import HTTPTypes

/// Fetches categories from the joinmastodon.org server directory (api.joinmastodon.org).
public struct GetServerDirectoryCategories: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryCategory]
    public typealias AuthorizationValue = Never

    public init(host: String = "api.joinmastodon.org") {
        self.host = host
    }

    public let host: String
    public var path: String { "/categories" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

/// Fetches categories from the joinmastodon.org server directory (api.joinmastodon.org).
public struct GetServerDirectoryCategories: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryCategory]
    public typealias AuthorizationType = Never

    public init(host: String = "api.joinmastodon.org") {
        self.authority = host
    }

    public let authority: String
    public var path: String { "/categories" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct GetV1AccountExcludeAntennas: HTTPEndpointRequest, Sendable {
    public typealias Response = [Antenna]

    public init(id: Account.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(id)/exclude_antennas" }
}

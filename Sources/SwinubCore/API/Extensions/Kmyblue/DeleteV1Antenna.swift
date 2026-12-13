import Foundation
import HTTPTypes

/// Kmyblue extension API (not part of the upstream Mastodon API).
/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1Antenna: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1AntennaResponse

    public init(id: Antenna.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Antenna.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String { "/api/v1/antennas/\(id)" }
}

/// - SeeAlso: https://github.com/kmycode/mastodon/wiki/アンテナAPI
public struct DeleteV1AntennaResponse: Codable, Sendable {}

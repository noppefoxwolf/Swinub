import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/announcements/#get
public struct GetV1Announcements: HTTPEndpointRequest, Sendable {
    public typealias Response = [Announcement]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var host: String { authorization.host }
    public var path: String { "/api/v1/announcements" }
    public let method: HTTPRequest.Method = .get
}

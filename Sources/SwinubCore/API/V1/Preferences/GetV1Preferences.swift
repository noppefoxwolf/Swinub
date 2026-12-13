import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/preferences/
public struct GetV1Preferences: HTTPEndpointRequest, Sendable {
    public typealias Response = Preferences

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/preferences" }
}

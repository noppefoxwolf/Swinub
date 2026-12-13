import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#verify_credentials
public struct GetV1AccountsVerifyCredentials: HTTPEndpointRequest, Sendable {
    public typealias Response = VerifyCredentialsAccount

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var host: String { authorization.host }
    public var path: String { "/api/v1/accounts/verify_credentials" }
    public let method: HTTPRequest.Method = .get
}

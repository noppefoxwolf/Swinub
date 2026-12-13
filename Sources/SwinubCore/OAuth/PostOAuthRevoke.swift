import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#revoke
public struct PostOAuthRevoke: HTTPEndpointRequest, Sendable {
    public typealias Response = PostOAuthRevokeResponse

    public init(host: String, clientID: String, clientSecret: String, token: String) {
        self.host = host
        self.clientID = clientID
        self.clientSecret = clientSecret
        self.token = token
    }

    var host: String
    var clientID: String
    var clientSecret: String
    var token: String

    public var authority: String { host }
    public var path: String { "/oauth/revoke" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        .jsonObject([
            "client_id": clientID,
            "client_secret": clientSecret,
            "token": token,
        ])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#revoke
public struct PostOAuthRevokeResponse: Codable, Sendable {}

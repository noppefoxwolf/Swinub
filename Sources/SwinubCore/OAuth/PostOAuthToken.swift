import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#token
public struct PostOAuthToken: HTTPEndpointRequest, Sendable {
    public typealias Response = OAuthToken

    public init(
        host: String,
        clientID: String,
        clientSecret: String,
        redirectURI: String,
        code: String,
        scopes: [OAuthScope]
    ) {
        self.host = host
        self.clientID = clientID
        self.clientSecret = clientSecret
        self.redirectURI = redirectURI
        self.code = code
        self.scopes = scopes
    }

    public let host: String
    let clientID: String
    let clientSecret: String
    let redirectURI: String
    let code: String
    let scopes: [OAuthScope]
    public var path: String { "/oauth/token" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        .jsonObject([
            "grant_type": "authorization_code",
            "client_id": clientID,
            "client_secret": clientSecret,
            "redirect_uri": redirectURI,
            "code": code,
            "scope": scopes.map(\.rawValue).joined(separator: " "),
        ])
    }

    public func decode(_ data: Data) throws -> OAuthToken {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode(OAuthToken.self, from: data)
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Token/
public struct OAuthToken: Codable, Sendable {
    public let accessToken: String
    public let tokenType: String
    public let scope: String
    public let createdAt: Date
}

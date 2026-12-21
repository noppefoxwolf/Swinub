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
        scopes: [OAuthScope],
        codeVerifier: String? = nil
    ) {
        self.host = host
        self.clientID = clientID
        self.clientSecret = clientSecret
        self.redirectURI = redirectURI
        self.code = code
        self.scopes = scopes
        self.codeVerifier = codeVerifier
    }

    public let host: String
    let clientID: String
    let clientSecret: String
    let redirectURI: String
    let code: String
    let scopes: [OAuthScope]
    let codeVerifier: String?
    public var path: String { "/oauth/token" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        var payload: [String: String] = [
            "grant_type": "authorization_code",
            "client_id": clientID,
            "client_secret": clientSecret,
            "redirect_uri": redirectURI,
            "code": code,
            "scope": scopes.map(\.rawValue).joined(separator: " "),
        ]
        if let codeVerifier {
            payload["code_verifier"] = codeVerifier
        }
        return .jsonObject(payload)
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

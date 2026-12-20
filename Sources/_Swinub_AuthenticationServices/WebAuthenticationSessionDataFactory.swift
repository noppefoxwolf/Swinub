import Foundation
import SwinubCore

/// Creates data for `ASWebAuthenticationSession`-based OAuth authorization.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#authorize
public struct WebAuthenticationSessionDataFactory: Sendable {
    public let host: String
    public let clientID: String
    public let redirectURI: String
    public let scopes: [OAuthScope]
    public let pkce: OAuthPKCE?
    public let state: String?

    public init(
        host: String,
        clientID: String,
        redirectURI: String,
        scopes: [OAuthScope] = [.read],
        pkce: OAuthPKCE? = nil,
        state: String? = nil
    ) {
        self.host = host
        self.clientID = clientID
        self.redirectURI = redirectURI
        self.scopes = scopes
        self.pkce = pkce
        self.state = state
    }

    /// https://docs.joinmastodon.org/methods/oauth/#authorize
    public func makeURL(
        locale: Locale = .current
    ) throws -> URL {
        var urlComponents = URLComponents()
        urlComponents.scheme = "https"
        urlComponents.host = host
        urlComponents.path = "/oauth/authorize"
        var queryItems = [
            // Should be set equal to code.
            URLQueryItem(name: "response_type", value: "code"),

            // The client ID, obtained during app registration.
            URLQueryItem(name: "client_id", value: clientID),

            // Set a URI to redirect the user to. If this parameter is set to urn:ietf:wg:oauth:2.0:oob then the authorization code will be shown instead. Must match one of the redirect_uris declared during app registration.
            URLQueryItem(name: "redirect_uri", value: redirectURI),

            // List of requested OAuth scopes, separated by spaces (or by pluses, if using query parameters). Must be a subset of scopes declared during app registration. If not provided, defaults to read.
            URLQueryItem(name: "scope", value: scopes.map(\.rawValue).joined(separator: " ")),

            // The ISO 639-1 two-letter language code to use while rendering the authorization form.
            URLQueryItem(
                name: "lang",
                value: locale.identifier
            ),
        ]

        if let pkce {
            queryItems.append(URLQueryItem(name: "code_challenge", value: pkce.codeChallenge))
            queryItems.append(URLQueryItem(name: "code_challenge_method", value: pkce.codeChallengeMethod))
        }

        if let state {
            queryItems.append(URLQueryItem(name: "state", value: state))
        }

        urlComponents.queryItems = queryItems
        let url = urlComponents.url
        guard let url else {
            throw AuthenticationServicesError(errorDescription: "Can not make auth url.")
        }
        return url
    }

    public func makeCallbackURLScheme() throws -> String {
        let redirectURL = URL(string: redirectURI)
        guard let callbackURLScheme = redirectURL?.scheme else {
            throw AuthenticationServicesError(errorDescription: "Can not make callback url.")
        }
        return callbackURLScheme
    }
}

private struct AuthenticationServicesError: LocalizedError, Sendable {
    let errorDescription: String?
}

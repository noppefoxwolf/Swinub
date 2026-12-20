import Foundation
import SwinubCore

/// OAuth authorization using the out-of-band (copy/paste code) flow.
/// Automatically discovers `S256` PKCE support via `/.well-known/oauth-authorization-server`
/// and falls back to non-PKCE for Mastodon servers older than 4.3.0.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#authorize
public struct OAuthAuthenticationService: Sendable {
    public static let redirectURI = "urn:ietf:wg:oauth:2.0:oob"

    private let session: any EndpointSession

    /// The session is required rather than defaulted so this target does
    /// not depend on the transport layer; pass `URLSession.shared` (from
    /// the `Swinub` umbrella or `_Swinub_Foundation`) for the usual case.
    public init(session: any EndpointSession) {
        self.session = session
    }

    public func makeAuthorizationRequest(
        host: String,
        clientName: String,
        scopes: [OAuthScope] = [.read],
        locale: Locale = .current
    ) async throws -> OAuthAuthorizationRequest {
        async let supportsPKCE = session.supportsS256PKCE(host: host)
        async let application = session.response(
            for: PostV1Apps(
                host: host,
                clientName: clientName,
                redirectURI: Self.redirectURI,
                scopes: scopes
            )
        ).response

        let resolvedApplication = try await application
        let pkce = await supportsPKCE ? OAuthPKCE.generate() : nil
        let state = OAuthPKCE.generateState()

        let authorizationURL = try WebAuthenticationSessionDataFactory(
            host: host,
            clientID: resolvedApplication.clientID,
            redirectURI: Self.redirectURI,
            scopes: scopes,
            pkce: pkce,
            state: state
        ).makeURL(locale: locale)

        return OAuthAuthorizationRequest(
            host: host,
            application: resolvedApplication,
            authorizationURL: authorizationURL,
            scopes: scopes,
            pkce: pkce,
            state: state
        )
    }

    public func exchange(
        code: String,
        for request: OAuthAuthorizationRequest
    ) async throws -> OAuthToken {
        try await session.response(
            for: PostOAuthToken(
                host: request.host,
                clientID: request.application.clientID,
                clientSecret: request.application.clientSecret,
                redirectURI: Self.redirectURI,
                code: code,
                scopes: request.scopes,
                codeVerifier: request.pkce?.codeVerifier
            )
        ).response
    }

    /// Validates `state` in `callbackURL`, extracts the authorization code, and exchanges it for a token.
    public func exchange(
        callbackURL: URL,
        for request: OAuthAuthorizationRequest
    ) async throws -> OAuthToken {
        let code = try OAuthCallback.extractCode(from: callbackURL, expectedState: request.state)
        return try await exchange(code: code, for: request)
    }
}

/// Parameters for an OAuth authorization request.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#authorize
public struct OAuthAuthorizationRequest: Sendable {
    public let host: String
    public let application: MastodonApplication
    public let authorizationURL: URL
    public let scopes: [OAuthScope]
    public let pkce: OAuthPKCE?
    public let state: String
}

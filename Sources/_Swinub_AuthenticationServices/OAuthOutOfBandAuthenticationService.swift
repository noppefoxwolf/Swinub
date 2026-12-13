import Foundation
import SwinubCore

/// OAuth authorization using the out-of-band (copy/paste code) flow.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#authorize
public struct OAuthOutOfBandAuthenticationService: Sendable {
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
    ) async throws -> OAuthOutOfBandAuthorizationRequest {
        let application = try await session.response(
            for: PostV1Apps(
                host: host,
                clientName: clientName,
                redirectURI: Self.redirectURI,
                scopes: scopes
            )
        ).response

        let authorizationURL = try WebAuthenticationSessionDataFactory(
            host: host,
            clientID: application.clientID,
            redirectURI: Self.redirectURI,
            scopes: scopes
        ).makeURL(locale: locale)

        return OAuthOutOfBandAuthorizationRequest(
            host: host,
            application: application,
            authorizationURL: authorizationURL,
            scopes: scopes
        )
    }

    public func exchange(
        code: String,
        for request: OAuthOutOfBandAuthorizationRequest
    ) async throws -> OAuthToken {
        try await session.response(
            for: PostOAuthToken(
                host: request.host,
                clientID: request.application.clientID,
                clientSecret: request.application.clientSecret,
                redirectURI: Self.redirectURI,
                code: code,
                scopes: request.scopes
            )
        ).response
    }
}

/// Parameters for an out-of-band OAuth authorization request.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#authorize
public struct OAuthOutOfBandAuthorizationRequest: Sendable {
    public let host: String
    public let application: MastodonApplication
    public let authorizationURL: URL
    public let scopes: [OAuthScope]
}

import Foundation
import HTTPTypes

/// Response of the OAuth Authorization Server Metadata discovery endpoint
/// (`/.well-known/oauth-authorization-server`, RFC 8414).
/// Added in Mastodon 4.3.0.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#discovery
public struct OAuthAuthorizationServerMetadata: Codable, Sendable, Equatable {
    public let issuer: String?
    public let authorizationEndpoint: String?
    public let tokenEndpoint: String?
    public let revocationEndpoint: String?
    public let userinfoEndpoint: String?
    public let scopesSupported: [String]?
    public let responseTypesSupported: [String]?
    public let grantTypesSupported: [String]?
    public let codeChallengeMethodsSupported: [String]?

    /// Whether the server advertises support for PKCE with the `S256` challenge method.
    public var supportsS256PKCE: Bool {
        codeChallengeMethodsSupported?.contains("S256") == true
    }
}

/// Discovers a server's OAuth Authorization Server Metadata via `/.well-known/oauth-authorization-server`.
/// - SeeAlso: https://docs.joinmastodon.org/methods/oauth/#discovery
public struct GetWellKnownOAuthAuthorizationServer: HTTPEndpointRequest, Sendable {
    public typealias Response = OAuthAuthorizationServerMetadata
    public typealias AuthorizationValue = Never

    public init(host: String) {
        self.host = host
    }

    public var path: String { "/.well-known/oauth-authorization-server" }
    public let method: HTTPRequest.Method = .get
    public let host: String
}

extension EndpointSession {
    /// Checks whether `host` advertises `S256` PKCE support in `/.well-known/oauth-authorization-server`.
    /// Returns `false` when discovery fails (for example, on Mastodon servers older than 4.3.0).
    public func supportsS256PKCE(host: String) async -> Bool {
        do {
            let (metadata, _) = try await response(
                for: GetWellKnownOAuthAuthorizationServer(host: host)
            )
            return metadata.supportsS256PKCE
        } catch {
            return false
        }
    }
}

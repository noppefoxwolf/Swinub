import Foundation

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

    /// Validates that `issuer` matches `https://<host>` per RFC 8414 §2 / §3.3
    /// (case-insensitive scheme/host, ignoring a trailing slash, rejecting userinfo/query/fragment/non-443 ports).
    public func matchesHost(_ host: String) -> Bool {
        guard let issuer,
              let issuerURL = URL(string: issuer),
              issuerURL.scheme?.lowercased() == "https",
              let issuerHost = issuerURL.host?.lowercased(),
              issuerURL.user == nil,
              issuerURL.password == nil,
              issuerURL.query == nil,
              issuerURL.fragment == nil,
              issuerURL.port == nil || issuerURL.port == 443
        else {
            return false
        }
        let path = issuerURL.path
        let isRootPath = path.isEmpty || path == "/"
        return isRootPath && issuerHost == host.lowercased()
    }
}

import Foundation
import HTTPTypes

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
    /// Falls back to `false` when the endpoint is explicitly absent (`404`, `405`, `410`, or `501`)
    /// or returns a non-JSON response (such as a `200` HTML SPA fallback on compatible servers).
    /// Cancellation, TLS/transport errors, other `5xx` errors, and RFC 8414 `issuer` mismatches
    /// are propagated instead of silently downgrading.
    public func supportsS256PKCE(host: String) async throws -> Bool {
        do {
            let (metadata, _) = try await response(
                for: GetWellKnownOAuthAuthorizationServer(host: host)
            )
            guard metadata.matchesHost(host) else {
                throw MessageError(
                    errorDescription: "OAuth authorization server metadata issuer does not match \(host)."
                )
            }
            return metadata.supportsS256PKCE
        } catch let error as SwinubError
            where error.httpResponse.status == .notFound
                || error.httpResponse.status == .methodNotAllowed
                || error.httpResponse.status == .gone
                || error.httpResponse.status == .notImplemented
        {
            return false
        } catch is DecodingError {
            return false
        }
    }
}

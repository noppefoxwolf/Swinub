#if canImport(CryptoKit)
import CryptoKit
import Foundation

/// Errors thrown when constructing an `OAuthPKCE` value with an invalid verifier.
public enum OAuthPKCEError: LocalizedError, Sendable, Equatable {
    case invalidCodeVerifier

    public var errorDescription: String? {
        switch self {
        case .invalidCodeVerifier:
            return "code_verifier must be 43 to 128 characters using only [A-Za-z0-9-._~]."
        }
    }
}

/// PKCE (RFC 7636) `code_verifier` / `code_challenge` pair using `S256`,
/// along with cryptographically random `state` generation.
/// Backed by `CryptoKit` (Apple platforms).
/// - SeeAlso: https://datatracker.ietf.org/doc/html/rfc7636
public struct OAuthPKCE: Sendable, Equatable {
    public let codeVerifier: String
    public let codeChallenge: String
    public var codeChallengeMethod: String { "S256" }

    /// Derives the `S256` code challenge from an existing RFC 7636-compliant `code_verifier`.
    public init(codeVerifier: String) throws {
        guard Self.isValidCodeVerifier(codeVerifier) else {
            throw OAuthPKCEError.invalidCodeVerifier
        }
        self.codeVerifier = codeVerifier
        let digest = SHA256.hash(data: Data(codeVerifier.utf8))
        self.codeChallenge = Self.base64URLEncode(Data(digest))
    }

    /// Generates a new PKCE pair with a 32-byte cryptographically random verifier
    /// (43 URL-safe unpadded base64url characters).
    public static func generate() -> OAuthPKCE {
        let verifier = base64URLEncode(randomData(byteCount: 32))
        // 32 random bytes base64url-encoded always produces 43 valid RFC 7636 characters.
        return try! OAuthPKCE(codeVerifier: verifier)
    }

    /// Generates a cryptographically random opaque `state` value for CSRF protection.
    /// Requires at least 16 random bytes (128 bits of entropy).
    /// - SeeAlso: https://datatracker.ietf.org/doc/html/rfc6749#section-10.12
    public static func generateState(byteCount: Int = 32) -> String {
        precondition(byteCount >= 16, "OAuth state requires at least 16 random bytes.")
        return base64URLEncode(randomData(byteCount: byteCount))
    }

    static func isValidCodeVerifier(_ value: String) -> Bool {
        let bytes = Array(value.utf8)
        guard (43...128).contains(bytes.count) else {
            return false
        }
        return bytes.allSatisfy { byte in
            switch byte {
            case 0x30...0x39, // 0-9
                 0x41...0x5A, // A-Z
                 0x61...0x7A, // a-z
                 0x2D,        // -
                 0x2E,        // .
                 0x5F,        // _
                 0x7E:        // ~
                return true
            default:
                return false
            }
        }
    }

    private static func randomData(byteCount: Int) -> Data {
        var generator = SystemRandomNumberGenerator()
        var bytes = [UInt8]()
        bytes.reserveCapacity(byteCount)
        for _ in 0..<byteCount {
            bytes.append(UInt8.random(in: .min ... .max, using: &generator))
        }
        return Data(bytes)
    }

    private static func base64URLEncode(_ data: Data) -> String {
        data
            .base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
#endif

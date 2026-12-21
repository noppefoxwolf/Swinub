import Foundation

#if canImport(CryptoKit)
import CryptoKit
#endif

/// Errors thrown while validating an OAuth authorization callback URL.
public enum OAuthCallbackError: LocalizedError, Sendable, Equatable {
    case invalidCallbackURL
    case duplicateParameter(String)
    case invalidExpectedState
    case missingState
    case stateMismatch
    case authorizationError(error: String, description: String?)
    case missingAuthorizationCode

    public var errorDescription: String? {
        switch self {
        case .invalidCallbackURL:
            return "Invalid OAuth callback URL."
        case .duplicateParameter(let name):
            return "OAuth callback contains duplicate parameter: \(name)."
        case .invalidExpectedState:
            return "Expected OAuth state must not be empty."
        case .missingState:
            return "OAuth callback is missing the state parameter."
        case .stateMismatch:
            return "OAuth callback state does not match the request."
        case .authorizationError(let error, let description):
            return [error, description].compactMap { $0 }.joined(separator: " ")
        case .missingAuthorizationCode:
            return "OAuth callback is missing the authorization code."
        }
    }
}

/// Validates an OAuth authorization callback URL and extracts its authorization code.
public enum OAuthCallback {
    /// Extracts the `code` query parameter from `url`.
    /// When `expectedState` is provided, the callback's `state` parameter must match it
    /// (checked before reading `code` or `error` to guard against CSRF).
    public static func extractCode(
        from url: URL,
        expectedState: String? = nil
    ) throws -> String {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw OAuthCallbackError.invalidCallbackURL
        }
        let queryItems = components.queryItems ?? []

        if let expectedState {
            guard !expectedState.isEmpty else {
                throw OAuthCallbackError.invalidExpectedState
            }
            guard let receivedState = try singleQueryValue(named: "state", in: queryItems) else {
                throw OAuthCallbackError.missingState
            }
            guard constantTimeEquals(receivedState, expectedState) else {
                throw OAuthCallbackError.stateMismatch
            }
        }

        if let error = try singleQueryValue(named: "error", in: queryItems), !error.isEmpty {
            let description = try singleQueryValue(named: "error_description", in: queryItems)
            throw OAuthCallbackError.authorizationError(error: error, description: description)
        }

        guard let code = try singleQueryValue(named: "code", in: queryItems), !code.isEmpty else {
            throw OAuthCallbackError.missingAuthorizationCode
        }

        return code
    }

    private static func singleQueryValue(
        named name: String,
        in queryItems: [URLQueryItem]
    ) throws -> String? {
        let matches = queryItems.filter { $0.name == name }
        if matches.count > 1 {
            throw OAuthCallbackError.duplicateParameter(name)
        }
        return matches.first?.value
    }

    private static func constantTimeEquals(_ lhs: String, _ rhs: String) -> Bool {
        #if canImport(CryptoKit)
        // Hash both inputs first so the comparison loop always operates on 32 bytes.
        let lhsDigest = Array(SHA256.hash(data: Data(lhs.utf8)))
        let rhsDigest = Array(SHA256.hash(data: Data(rhs.utf8)))
        #else
        let lhsDigest = Array(lhs.utf8)
        let rhsDigest = Array(rhs.utf8)
        guard lhsDigest.count == rhsDigest.count else {
            return false
        }
        #endif
        var diff: UInt8 = 0
        for (l, r) in zip(lhsDigest, rhsDigest) {
            diff |= l ^ r
        }
        return diff == 0
    }
}

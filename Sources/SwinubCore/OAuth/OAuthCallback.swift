import Foundation

/// Errors thrown while validating an OAuth authorization callback URL.
public enum OAuthCallbackError: LocalizedError, Sendable, Equatable {
    case invalidCallbackURL
    case missingState
    case stateMismatch
    case authorizationError(error: String, description: String?)
    case missingAuthorizationCode

    public var errorDescription: String? {
        switch self {
        case .invalidCallbackURL:
            return "Invalid OAuth callback URL."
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
            guard let receivedState = queryItems.first(where: { $0.name == "state" })?.value else {
                throw OAuthCallbackError.missingState
            }
            guard constantTimeEquals(receivedState, expectedState) else {
                throw OAuthCallbackError.stateMismatch
            }
        }

        if let error = queryItems.first(where: { $0.name == "error" })?.value {
            let description = queryItems.first(where: { $0.name == "error_description" })?.value
            throw OAuthCallbackError.authorizationError(error: error, description: description)
        }

        guard let code = queryItems.first(where: { $0.name == "code" })?.value, !code.isEmpty else {
            throw OAuthCallbackError.missingAuthorizationCode
        }

        return code
    }

    private static func constantTimeEquals(_ lhs: String, _ rhs: String) -> Bool {
        let lhsBytes = Array(lhs.utf8)
        let rhsBytes = Array(rhs.utf8)
        guard lhsBytes.count == rhsBytes.count else {
            return false
        }
        var diff: UInt8 = 0
        for (l, r) in zip(lhsBytes, rhsBytes) {
            diff |= l ^ r
        }
        return diff == 0
    }
}

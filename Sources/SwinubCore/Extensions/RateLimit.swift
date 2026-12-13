import Foundation

/// Rate-limit state parsed from the `X-RateLimit-*` response headers.
///
/// Read it from `HTTPResponse.rateLimit` instead of digging the header
/// fields out by hand. Each field is `nil` when the server did not send
/// that header (or sent a value that does not parse).
public struct RateLimit: Equatable, Sendable {
    /// `X-RateLimit-Limit`: requests allowed in the current window.
    public let limit: Int?
    /// `X-RateLimit-Remaining`: requests left in the current window.
    public let remaining: Int?
    /// `X-RateLimit-Reset`: when the current window resets.
    public let reset: Date?

    public init(limit: Int?, remaining: Int?, reset: Date?) {
        self.limit = limit
        self.remaining = remaining
        self.reset = reset
    }
}

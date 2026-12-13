import Foundation
import HTTPTypes

public extension HTTPField.Name {
    static let link = Self("Link")!
    /// `X-RateLimit-Limit`. Prefer `HTTPResponse.rateLimit` over reading
    /// these header fields directly.
    static let limit = Self("X-RateLimit-Limit")!
    /// `X-RateLimit-Remaining`. See `HTTPResponse.rateLimit`.
    static let remaining = Self("X-RateLimit-Remaining")!
    /// `X-RateLimit-Reset`. See `HTTPResponse.rateLimit`.
    static let reset = Self("X-RateLimit-Reset")!
}

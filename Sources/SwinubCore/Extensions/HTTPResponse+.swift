import HTTPTypes
import Foundation

extension HTTPResponse {
    /// The `max_id`/`min_id` pagination cursors from the `Link` header.
    public var cursors: (previous: PreviousCursor?, next: NextCursor?) {
        guard let linkFieldValue = headerFields[.link] else { return (nil, nil) }
        let decoder = ResponseHeaderLinkDecoder()
        return decoder.decode(from: Data(linkFieldValue.utf8))
    }

    /// The full `next`/`prev` pagination links from the `Link` header,
    /// including offset-based paging and every other query item.
    public var paginationLinks: PaginationLinks {
        guard let linkFieldValue = headerFields[.link] else {
            return PaginationLinks(previous: nil, next: nil)
        }
        return ResponseHeaderLinkDecoder().decodeLinks(from: linkFieldValue)
    }

    /// The rate-limit state from the `X-RateLimit-*` headers, or `nil`
    /// when the response carries none of them.
    ///
    /// Available on error responses too, so a `429` handler can read
    /// `reset` from the `HTTPResponse` in the thrown `SwinubError`.
    public var rateLimit: RateLimit? {
        let limit = headerFields[.limit]
        let remaining = headerFields[.remaining]
        let reset = headerFields[.reset]
        guard limit != nil || remaining != nil || reset != nil else { return nil }
        return RateLimit(
            limit: limit.flatMap({ Int($0.trimmingCharacters(in: .whitespaces)) }),
            remaining: remaining.flatMap({ Int($0.trimmingCharacters(in: .whitespaces)) }),
            reset: reset.flatMap(Self.parseRateLimitReset)
        )
    }

    /// Mastodon sends an ISO 8601 timestamp; some compatible servers send
    /// epoch seconds. Accept both.
    private static func parseRateLimitReset(_ value: String) -> Date? {
        let value = value.trimmingCharacters(in: .whitespaces)
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractional.date(from: value) { return date }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        if let date = plain.date(from: value) { return date }
        if let epoch = TimeInterval(value) {
            return Date(timeIntervalSince1970: epoch)
        }
        return nil
    }
}

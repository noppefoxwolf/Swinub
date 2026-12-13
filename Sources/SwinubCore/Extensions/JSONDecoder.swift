import Foundation

extension JSONDecoder.DateDecodingStrategy {
    /// ISO 8601 internet date-time, with or without fractional seconds.
    ///
    /// Mastodon returns fractional seconds, but compatible servers and some
    /// endpoints omit them, so both forms are accepted.
    public static var iso8601WithOptionalFractionalSeconds: Self {
        .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)

            let fractionalFormatter = ISO8601DateFormatter()
            fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractionalFormatter.date(from: value) {
                return date
            }

            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: value) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot decode date string \(value)"
            )
        }
    }

    /// ISO 8601 internet date-time, with or without fractional seconds.
    ///
    /// Despite the name, fractional seconds are optional; see
    /// ``iso8601WithOptionalFractionalSeconds``.
    public static var millisecondsISO8601: Self {
        .iso8601WithOptionalFractionalSeconds
    }
}

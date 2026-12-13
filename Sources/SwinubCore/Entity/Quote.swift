import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Quote/
/// A quote state. Compatible servers can return additional values, so
/// unknown states decode instead of failing the whole status.
public struct QuoteState: RawRepresentable, CaseIterable, Codable, Equatable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let pending = Self(rawValue: "pending")
    public static let accepted = Self(rawValue: "accepted")
    public static let rejected = Self(rawValue: "rejected")
    public static let revoked = Self(rawValue: "revoked")
    public static let deleted = Self(rawValue: "deleted")
    public static let unauthorized = Self(rawValue: "unauthorized")

    public static let allCases: [Self] = [
        .pending, .accepted, .rejected, .revoked, .deleted, .unauthorized,
    ]
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Quote/
public struct Quote: Codable, Sendable {
    public let state: QuoteState
    public let quotedStatus: Boxed<Status>?

    public init(from decoder: any Decoder) throws {
        var state: QuoteState
        var quotedStatus: Boxed<Status>?

        do {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            state = try container.decode(QuoteState.self, forKey: .state)
            quotedStatus = try container.decodeIfPresent(
                Boxed<Status>.self,
                forKey: .quotedStatus
            )
        } catch {
            do {
                // Fedibird variant.
                let container = try decoder.singleValueContainer()
                state = .accepted
                quotedStatus = try container.decode(Boxed<Status>.self)
            } catch {
                throw error
            }
        }

        self.state = state
        self.quotedStatus = quotedStatus
    }
}

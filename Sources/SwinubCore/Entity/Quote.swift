import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/Quote/
public enum QuoteState: String, CaseIterable, Codable, Sendable {
    case pending
    case accepted
    case rejected
    case revoked
    case deleted
    case unauthorized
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

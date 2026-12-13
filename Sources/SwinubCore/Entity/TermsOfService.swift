import Foundation

// https://docs.joinmastodon.org/entities/TermsOfService/
public struct TermsOfService: Codable, Sendable {
    public let effectiveDate: String
    public let effective: Bool
    public let content: String
    public let succeededBy: Indirect<TermsOfService>?
}

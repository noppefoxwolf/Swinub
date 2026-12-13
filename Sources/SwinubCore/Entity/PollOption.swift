/// - SeeAlso: https://docs.joinmastodon.org/entities/Poll/
public struct PollOption: Codable, Sendable {
    public let title: String
    public let votesCount: Int?
}

// https://docs.joinmastodon.org/entities/FamiliarFollowers/
public struct FamiliarFollowersResult: Codable, Identifiable, Sendable {
    public let id: Account.ID
    public let accounts: [Account]
}

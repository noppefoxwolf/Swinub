/// - SeeAlso: https://docs.joinmastodon.org/entities/Search/
public struct SearchResults: Codable, Sendable {
    public let accounts: [Account]
    public let statuses: [Status]
    public let hashtags: [Tag]
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Context/
public struct StatusContext: Codable, Sendable {
    public let ancestors: [Status]
    public let descendants: [Status]
}

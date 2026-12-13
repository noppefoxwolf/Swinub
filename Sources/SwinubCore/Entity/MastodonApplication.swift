/// - SeeAlso: https://docs.joinmastodon.org/entities/Application/
public struct MastodonApplication: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let website: String?
    public let redirectURI: String
    public let clientID: String
    public let clientSecret: String
    public let vapidKey: String?

    enum CodingKeys: String, CodingKey {
        case id, name, website
        case redirectURI = "redirectUri"
        case clientID = "clientId"
        case clientSecret, vapidKey
    }
}

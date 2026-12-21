/// - SeeAlso: https://docs.joinmastodon.org/entities/Translation/
public struct StatusTranslation: Codable, Sendable {
    public let content: String
    public let detectedSourceLanguage: String
    public let provider: String
}

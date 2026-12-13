import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/entities/Error/
public struct MastodonError: LocalizedError, Decodable, Sendable {
    enum CodingKeys: CodingKey {
        case error
        case errorDescription
    }

    public let error: String
    public let description: String?

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.error = try container.decode(String.self, forKey: .error)
        // Workaround: the response uses the error_description key, so decode it under that name.
        self.description = try container.decodeIfPresent(String.self, forKey: .errorDescription)
    }

    init(error: String, errorDescription: String?) {
        self.error = error
        self.description = errorDescription
    }
}

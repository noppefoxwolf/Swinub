import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/entities/V1_Instance/
public struct InstanceV1: Codable, Sendable {
    public let uri: String
    public let title: String
    public let shortDescription: String?
    public let description: String
    public let version: String
    public let stats: Stats
    // Optional because some servers omit rules.
    // https://pawoo.net
    public let rules: [Rule]?

    public let urls: URLs?

    public let thumbnail: URL?
    // Optional because some servers omit configuration.
    // https://community.4nonome.com/api/v1/instance
    // https://docs.joinmastodon.org/entities/Instance/#configuration
    public let configuration: InstanceConfiguration?

    public let fedibirdCapabilities: [NonFrozenEnum<FedibirdCapability>]?
    // Fedibird quote_id support flag. Mastodon upstream uses quoted_status_id and apiVersions.
    public let featureQuote: Bool?
    public let registrations: Bool?
    public let approvalRequired: Bool?

}

extension InstanceV1 {
    public struct URLs: Codable, Sendable {
        public let streamingApi: String?
    }
}

extension InstanceV1 {
    private enum DecodingKeys: String, CodingKey {
        case uri, title, shortDescription, description, version, stats, rules, urls, thumbnail, configuration, fedibirdCapabilities, featureQuote, registrations, approvalRequired
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        self.uri = try container.decode(String.self, forKey: .uri)
        self.title = try container.decode(String.self, forKey: .title)
        self.shortDescription = try container.decodeIfPresent(String.self, forKey: .shortDescription)
        self.description = try container.decode(String.self, forKey: .description)
        self.version = try container.decode(String.self, forKey: .version)
        self.stats = try container.decode(Stats.self, forKey: .stats)
        self.rules = try container.decodeIfPresent([Rule].self, forKey: .rules)
        self.urls = try container.decodeIfPresent(URLs.self, forKey: .urls)
        self.thumbnail = try container.decodeLenientURLIfPresent(forKey: .thumbnail)
        self.configuration = try container.decodeIfPresent(InstanceConfiguration.self, forKey: .configuration)
        self.fedibirdCapabilities = try container.decodeIfPresent([NonFrozenEnum<FedibirdCapability>].self, forKey: .fedibirdCapabilities)
        self.featureQuote = try container.decodeIfPresent(Bool.self, forKey: .featureQuote)
        self.registrations = try container.decodeIfPresent(Bool.self, forKey: .registrations)
        self.approvalRequired = try container.decodeIfPresent(Bool.self, forKey: .approvalRequired)
    }
}

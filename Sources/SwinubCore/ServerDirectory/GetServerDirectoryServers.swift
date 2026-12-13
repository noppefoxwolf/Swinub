import Foundation
import HTTPTypes

/// Fetches servers from the joinmastodon.org server directory (api.joinmastodon.org).
public struct GetServerDirectoryServers: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryServer]
    public typealias AuthorizationValue = Never

    public init(
        host: String = "api.joinmastodon.org",
        language: String? = nil,
        category: String? = nil,
        region: String? = nil,
        ownership: String? = nil,
        registrations: String? = nil
    ) {
        self.host = host
        self.language = language
        self.category = category
        self.region = region
        self.ownership = ownership
        self.registrations = registrations
    }

    public let host: String
    public var path: String { "/servers" }
    public let method: HTTPRequest.Method = .get

    public let language: String?
    public let category: String?
    public let region: String?
    public let ownership: String?
    public let registrations: String?

    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let language {
            items.append(URLQueryItem(name: "language", value: language))
        }
        if let category {
            items.append(URLQueryItem(name: "category", value: category))
        }
        if let region {
            items.append(URLQueryItem(name: "region", value: region))
        }
        if let ownership {
            items.append(URLQueryItem(name: "ownership", value: ownership))
        }
        if let registrations {
            items.append(URLQueryItem(name: "registrations", value: registrations))
        }
        return items
    }
}

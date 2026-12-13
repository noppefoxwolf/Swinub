import Foundation
import HTTPTypes

/// Fetches servers from the joinmastodon.org server directory (api.joinmastodon.org).
public struct GetServerDirectoryServers: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryServer]
    public typealias AuthorizationType = Never

    public init(
        host: String = "api.joinmastodon.org",
        language: String? = nil,
        category: String? = nil,
        region: String? = nil,
        ownership: String? = nil,
        registrations: String? = nil
    ) {
        self.authority = host
        self.language = language
        self.category = category
        self.region = region
        self.ownership = ownership
        self.registrations = registrations
    }

    public let authority: String
    public var path: String { "/servers" }
    public let method: HTTPRequest.Method = .get

    public var language: String?
    public var category: String?
    public var region: String?
    public var ownership: String?
    public var registrations: String?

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

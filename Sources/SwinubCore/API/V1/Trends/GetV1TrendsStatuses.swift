import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/trends/#statuses
public struct GetV1TrendsStatuses: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(host: String, limit: Int? = nil, offset: Int? = nil, language: String? = nil) {
        self.host = host
        self.limit = limit
        self.offset = offset
        self.language = language
    }

    public let host: String
    let limit: Int?
    let offset: Int?
    let language: String?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/trends/statuses" }
    
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        if let limit = limit {
            items.append(URLQueryItem(name: "limit", value: String(limit)))
        }
        
        if let offset = offset {
            items.append(URLQueryItem(name: "offset", value: String(offset)))
        }
        
        if let language {
            items.append(URLQueryItem(name: "lang", value: language))
        }
        
        return items
    }
}
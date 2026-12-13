import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/timelines/#home
public struct GetV1TimelinesHome: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var sinceID: Status.ID? = nil
    public var nextCursor: NextCursor? = nil
    public var previousCursor: PreviousCursor? = nil
    public var limit: Int = 20

    public var host: String { authorization.host }
    public let path = "/api/v1/timelines/home"
    public let method: HTTPRequest.Method = .get
    public var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let sinceID = sinceID?.rawValue {
            items.append(URLQueryItem(name: "since_id", value: sinceID))
        }
        if let maxID = nextCursor?.maxID {
            items.append(URLQueryItem(name: "max_id", value: maxID))
        }
        if let minID = previousCursor?.minID {
            items.append(URLQueryItem(name: "min_id", value: minID))
        }
        items.append(URLQueryItem(name: "limit", value: String(limit)))
        return items
    }
}

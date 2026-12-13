import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/favourites/#get
public struct GetV1AccountsFavourites: HTTPEndpointRequest, Sendable {
    public typealias Response = [Status]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }
    public let authorization: Authorization
    public var sinceID: Status.ID? = nil
    public var nextCursor: NextCursor? = nil
    public var previousCursor: PreviousCursor? = nil
    public var limit: Int = 20

    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/favourites" }
    public var host: String { authorization.host }
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "since_id", value: sinceID?.rawValue),
            URLQueryItem(name: "max_id", value: nextCursor?.maxID),
            URLQueryItem(name: "min_id", value: previousCursor?.minID),
            URLQueryItem(name: "limit", value: "\(limit)"),
        ]
    }
}

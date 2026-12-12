import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/markers/#get
public struct GetV1Markers: HTTPEndpointRequest, Sendable {
    public typealias Response = [String: Marker]

    public init(
        timelines: [MarkerTimeline],
        authorization: Authorization
    ) {
        self.timelines = timelines
        self.authorization = authorization
    }

    public let timelines: [MarkerTimeline]
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/markers" }
    public var queryItems: [URLQueryItem] {
        timelines.map {
            URLQueryItem(name: "timeline[]", value: $0.rawValue)
        }
    }
}

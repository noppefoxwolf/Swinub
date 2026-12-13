import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/markers/#create
public struct PostV1Markers: HTTPEndpointRequest, Sendable {
    public typealias Response = [String: Marker]

    public init(
        homeLastReadID: String? = nil,
        notificationsLastReadID: String? = nil,
        authorization: Authorization
    ) {
        self.homeLastReadID = homeLastReadID
        self.notificationsLastReadID = notificationsLastReadID
        self.authorization = authorization
    }

    public let homeLastReadID: String?
    public let notificationsLastReadID: String?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/markers" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let homeLastReadID {
            json["home"] = ["last_read_id": homeLastReadID]
        }
        if let notificationsLastReadID {
            json["notifications"] = ["last_read_id": notificationsLastReadID]
        }
        return .jsonObject(json)
    }
}

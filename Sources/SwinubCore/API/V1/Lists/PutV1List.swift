import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/lists/#update
public struct PutV1List: HTTPEndpointRequest, Sendable {
    public typealias Response = List

    public init(
        id: List.ID,
        title: String,
        repliesPolicy: List.RepliesPolicy? = nil,
        exclusive: Bool? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.title = title
        self.repliesPolicy = repliesPolicy
        self.exclusive = exclusive
        self.authorization = authorization
    }

    public let id: List.ID
    public let title: String
    public let repliesPolicy: List.RepliesPolicy?
    public let exclusive: Bool?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/lists/\(id)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [
            "title": title
        ]
        if let repliesPolicy {
            json["replies_policy"] = repliesPolicy.rawValue
        }
        if let exclusive {
            json["exclusive"] = exclusive
        }
        return .jsonObject(json)
    }
}

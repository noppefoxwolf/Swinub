import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/tags/#unfollow
public struct PostV1TagUnfollow: HTTPEndpointRequest, Sendable {
    public typealias Response = Tag

    public init(id: String, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }
    let id: String
    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String {
        let tag = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        return "/api/v1/tags/\(tag)/unfollow"
    }
}

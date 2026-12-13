import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/tags/#get
public struct GetV1TagsByID: HTTPEndpointRequest, Sendable {
    public typealias Response = Tag

    public init(id: String, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }
    let id: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String {
        let tag = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
        return "/api/v1/tags/\(tag)"
    }
}

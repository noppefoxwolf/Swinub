import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/media/#v2
public struct PostV2Media: HTTPEndpointRequest, Sendable {
    public typealias Response = MediaAttachment

    public init(
        authorization: Authorization,
        file: MultipartFormItem.Part
    ) {
        self.authorization = authorization
        self.file = file
    }

    public let authorization: Authorization
    public let file: MultipartFormItem.Part
    public var description: String?

    public var authority: String { authorization.host }
    public var path: String { "/api/v2/media" }
    public let method: HTTPRequest.Method = .post

    public var body: EndpointRequestBody? {
        .multipart([
            MultipartFormItem(name: "file", part: file),
            MultipartFormItem(name: "description", value: description),
        ])
    }
}

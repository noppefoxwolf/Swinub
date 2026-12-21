import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/statuses/#translate
public struct PostV1StatusesTranslate: HTTPEndpointRequest, Sendable {
    public typealias Response = StatusTranslation

    /// ISO 639 language code
    public init(id: Status.ID, language: String? = nil, authorization: Authorization) {
        self.authorization = authorization
        self.statusID = id
        self.language = language
    }

    public let authorization: Authorization
    public let statusID: Status.ID
    let language: String?
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/statuses/\(statusID)/translate" }
    public var body: EndpointRequestBody? {
        .jsonObject([
            "lang": language
        ])
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/entities/Translation/
public struct StatusTranslation: Codable, Sendable {
    public let content: String
    public let detectedSourceLanguage: String
    public let provider: String
}

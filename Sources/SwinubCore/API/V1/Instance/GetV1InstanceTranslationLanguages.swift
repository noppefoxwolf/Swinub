import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#translation_languages
public struct GetV1InstanceTranslationLanguages: HTTPEndpointRequest, Sendable {
    public typealias Response = [String: [String]]
    public typealias AuthorizationValue = Authorization?

    public init(host: String, authorization: Authorization? = nil) {
        self.host = host
        self.authorization = authorization
    }

    public let host: String
    public let authorization: Authorization?
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/instance/translation_languages" }
}

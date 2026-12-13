import Foundation
import HTTPTypes

public struct GetServerDirectoryLanguages: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryLanguage]
    public typealias AuthorizationType = Never

    public init(host: String = "api.joinmastodon.org") {
        self.authority = host
    }

    public let authority: String
    public var path: String { "/languages" }
    public let method: HTTPRequest.Method = .get
}

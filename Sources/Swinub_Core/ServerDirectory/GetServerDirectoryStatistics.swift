import Foundation
import HTTPTypes

public struct GetServerDirectoryStatistics: HTTPEndpointRequest, Sendable {
    public typealias Response = [ServerDirectoryStatistic]
    public typealias AuthorizationType = Never

    public init(host: String = "api.joinmastodon.org") {
        self.authority = host
    }

    public let authority: String
    public var path: String { "/statistics" }
    public let method: HTTPRequest.Method = .get
}

import Foundation
import HTTPTypes

// https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/domain_subscribes_controller.rb
public struct GetV1DomainSubscribes: HTTPEndpointRequest, Sendable {
    public typealias Response = [DomainSubscribe]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/domain_subscribes" }
}

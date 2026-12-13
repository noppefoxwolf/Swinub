import Foundation
import HTTPTypes

// https://github.com/fedibird/mastodon/blob/fedibird/app/controllers/api/v1/domain_subscribes_controller.rb
public struct GetV1DomainSubscriptions: HTTPEndpointRequest, Sendable {
    public typealias Response = [DomainSubscription]

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/domain_subscribes" }
}

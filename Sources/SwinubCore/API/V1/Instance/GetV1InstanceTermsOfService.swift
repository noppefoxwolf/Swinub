import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/instance/#terms_of_service
public struct GetV1InstanceTermsOfService: HTTPEndpointRequest, Sendable {
    public typealias Response = TermsOfService
    public typealias AuthorizationType = Authorization?

    public init(host: String, date: String? = nil, authorization: Authorization? = nil) {
        self.host = host
        self.date = date
        self.authorization = authorization
    }

    public let host: String
    public let date: String?
    public var authorization: Authorization?
    public var authority: String { host }
    public let method: HTTPRequest.Method = .get
    public var path: String {
        if let date { return "/api/v1/instance/terms_of_service/\(date)" }
        return "/api/v1/instance/terms_of_service"
    }
}

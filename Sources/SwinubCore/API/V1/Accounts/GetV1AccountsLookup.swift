import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/accounts/#lookup
public struct GetV1AccountsLookup: HTTPEndpointRequest, Sendable {
    public typealias Response = Account
    public typealias AuthorizationValue = Never

    public init(host: String, acct: String) {
        self.host = host
        self.acct = acct
    }

    public let host: String
    public let acct: String
    public var path: String { "/api/v1/accounts/lookup" }
    public let method: HTTPRequest.Method = .get
    public var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "acct", value: acct)
        ]
    }
}

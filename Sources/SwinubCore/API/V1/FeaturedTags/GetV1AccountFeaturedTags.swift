import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/featured_tags/#get-account
public struct GetV1AccountFeaturedTags: HTTPEndpointRequest, Sendable {
    public typealias Response = [FeaturedTag]

    public init(id: Account.ID, authorization: Authorization) {
        self.accountID = id
        self.authorization = authorization
    }

    public let accountID: Account.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/accounts/\(accountID)/featured_tags" }
}

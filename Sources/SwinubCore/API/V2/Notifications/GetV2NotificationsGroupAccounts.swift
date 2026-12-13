import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/grouped_notifications/#get-group-accounts
public struct GetV2NotificationsGroupAccounts: HTTPEndpointRequest, Sendable {
    public typealias Response = [Account]

    public init(groupKey: String, authorization: Authorization) {
        self.groupKey = groupKey
        self.authorization = authorization
    }

    public let groupKey: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v2/notifications/\(groupKey)/accounts" }
}

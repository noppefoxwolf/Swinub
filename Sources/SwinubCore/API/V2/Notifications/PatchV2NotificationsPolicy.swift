import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/notifications/#update-the-filtering-policy-for-notifications
public struct PatchV2NotificationsPolicy: HTTPEndpointRequest, Sendable {
    public typealias Response = NotificationPolicy

    public init(authorization: Authorization) {
        self.authorization = authorization
    }

    public let authorization: Authorization
    public var forNotFollowing: NotificationPolicy.Value?
    public var forNotFollowers: NotificationPolicy.Value?
    public var forNewAccounts: NotificationPolicy.Value?
    public var forPrivateMentions: NotificationPolicy.Value?
    public var forLimitedAccounts: NotificationPolicy.Value?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .patch
    public var path: String { "/api/v2/notifications/policy" }
    public var body: EndpointRequestBody? {
        var parameters: [String: String] = [:]
        if let forNotFollowing { parameters["for_not_following"] = forNotFollowing.rawValue }
        if let forNotFollowers { parameters["for_not_followers"] = forNotFollowers.rawValue }
        if let forNewAccounts { parameters["for_new_accounts"] = forNewAccounts.rawValue }
        if let forPrivateMentions { parameters["for_private_mentions"] = forPrivateMentions.rawValue }
        if let forLimitedAccounts { parameters["for_limited_accounts"] = forLimitedAccounts.rawValue }
        return .jsonObject(parameters)
    }
}

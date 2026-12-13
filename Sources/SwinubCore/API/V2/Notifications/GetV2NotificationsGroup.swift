import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/grouped_notifications/#get-notification-group
public struct GetV2NotificationsGroup: HTTPEndpointRequest, Sendable {
    public typealias Response = GroupedNotificationsResults

    public init(groupKey: String, authorization: Authorization) {
        self.groupKey = groupKey
        self.authorization = authorization
    }

    public let groupKey: String
    public let authorization: Authorization
    public var supportedTypes: [String]?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v2/notifications/\(groupKey)" }
    public var queryItems: [URLQueryItem] {
        guard let supportedTypes else { return [] }
        return (supportedTypes.isEmpty ? [""] : supportedTypes).map {
            URLQueryItem(name: "supported_types[]", value: $0)
        }
    }
}

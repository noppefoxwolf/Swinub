import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/methods/notifications/
public struct NotificationUnreadCount: Codable, Sendable {
    public let count: Int
}

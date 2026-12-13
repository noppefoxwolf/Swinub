import Foundation

// https://docs.joinmastodon.org/entities/NotificationPolicy/
public struct NotificationPolicy: Codable, Sendable {
    public let forNotFollowing: Value
    public let forNotFollowers: Value
    public let forNewAccounts: Value
    public let forPrivateMentions: Value
    public let forLimitedAccounts: Value
    public let summary: Summary

    public struct Value: RawRepresentable, Codable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static let accept = Self(rawValue: "accept")
        public static let filter = Self(rawValue: "filter")
        public static let drop = Self(rawValue: "drop")
    }

    public struct Summary: Codable, Sendable {
        public let pendingRequestsCount: Int
        public let pendingNotificationsCount: Int
    }
}

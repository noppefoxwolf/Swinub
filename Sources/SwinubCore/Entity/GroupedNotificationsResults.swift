import Foundation

// https://docs.joinmastodon.org/methods/grouped_notifications/
public struct GroupedNotificationsResults: Codable, Sendable {
    public let accounts: [Account]
    public let partialAccounts: [PartialAccountWithAvatar]?
    public let statuses: [Status]
    public let notificationGroups: [NotificationGroup]
}

// https://docs.joinmastodon.org/entities/PartialAccountWithAvatar/
public struct PartialAccountWithAvatar: Codable, Identifiable, Sendable {
    public let id: Account.ID
    public let acct: String
    public let url: URL?
    public let avatar: URL?
    public let avatarStatic: URL?
    public let locked: Bool
    public let bot: Bool
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/grouped_notifications/
public struct NotificationGroup: Codable, Sendable {
    public let groupKey: String
    public let notificationsCount: Int
    public let type: Notification.Kind
    public let mostRecentNotificationId: String
    public let pageMinId: String?
    public let pageMaxId: String?
    public let latestPageNotificationAt: Date?
    public let sampleAccountIds: [Account.ID]
    public let statusId: Status.ID?
    public let report: Report?
    public let event: Notification.RelationshipSeveranceEvent?
    public let moderationWarning: Notification.ModerationWarning?
    public let fallback: Notification.Fallback?
    public let collection: Notification.Collection?
}

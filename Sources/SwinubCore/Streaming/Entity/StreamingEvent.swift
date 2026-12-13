// https://docs.joinmastodon.org/methods/streaming/#events
struct StreamingEventType: Codable, Sendable, Equatable {
    let rawValue: String

    init(rawValue: String) {
        self.rawValue = rawValue
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.rawValue = try container.decode(String.self)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    static var update: Self { Self(rawValue: "update") }
    static var delete: Self { Self(rawValue: "delete") }
    static var notification: Self { Self(rawValue: "notification") }
    static var filtersChanged: Self { Self(rawValue: "filters_changed") }
    static var conversation: Self { Self(rawValue: "conversation") }
    static var announcement: Self { Self(rawValue: "announcement") }
    static var announcementReaction: Self { Self(rawValue: "announcement.reaction") }
    static var announcementDelete: Self { Self(rawValue: "announcement.delete") }
    static var statusUpdate: Self { Self(rawValue: "status.update") }
    static var notificationsMerged: Self { Self(rawValue: "notifications_merged") }
    static var encryptedMessage: Self { Self(rawValue: "encrypted_message") }
    static var encryptedMessageLegacy: Self { Self(rawValue: "encryptedMessage") }
}

/// An emoji reaction to an announcement, from the
/// `announcement.reaction` streaming event.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/#events
public struct AnnouncementReaction: Codable, Equatable, Sendable {
    public let name: String
    public let count: Int
    public let announcementID: Announcement.ID

    enum CodingKeys: String, CodingKey {
        case name
        case count
        // Streaming payloads are decoded with convertFromSnakeCase, which
        // turns `announcement_id` into `announcementId`.
        case announcementID = "announcementId"
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/#events
public enum StreamingEvent: Sendable {
    case update(Status)
    case delete(statusID: Status.ID)
    case notification(Notification)
    case filtersChanged
    case conversation(Conversation)
    case announcement(Announcement)
    case announcementReaction(AnnouncementReaction)
    case announcementDelete(announcementID: Announcement.ID)
    case statusUpdate(Status)
    case notificationsMerged
    /// The raw payload string, kept undecoded because its shape is not
    /// part of the documented streaming API.
    case encryptedMessage(payload: String?)
    /// An event this version does not know, with its raw payload string
    /// preserved so callers can still handle it.
    case unknown(name: String, payload: String?)
}

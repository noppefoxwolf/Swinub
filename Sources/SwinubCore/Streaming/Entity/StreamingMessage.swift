import Foundation

/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/#events
public struct StreamingMessage: Decodable, Sendable {
    public let streams: [StreamingKind]
    public let event: StreamingEvent

    enum CodingKeys: String, CodingKey {
        case streams = "stream"
        case event
        case payload
    }

    public init(from decoder: any Decoder) throws {
        let jsonDecoder = JSONDecoder()
        jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        jsonDecoder.dateDecodingStrategy = .iso8601WithOptionalFractionalSeconds

        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.streams = try container.decode([StreamingKind].self, forKey: .streams)
        let eventType = try container.decode(StreamingEventType.self, forKey: .event)
        switch eventType {
        case .update:
            let payload = try container.decode(String.self, forKey: .payload)
            let status = try jsonDecoder.decode(Status.self, from: Data(payload.utf8))
            event = .update(status)
        case .delete:
            let payload = try container.decode(String.self, forKey: .payload)
            event = .delete(statusID: .init(rawValue: payload))
        case .notification:
            let payload = try container.decode(String.self, forKey: .payload)
            let notification = try jsonDecoder.decode(
                Notification.self,
                from: Data(payload.utf8)
            )
            event = .notification(notification)
        case .filtersChanged:
            event = .filtersChanged
        case .conversation:
            let payload = try container.decode(String.self, forKey: .payload)
            let conversation = try jsonDecoder.decode(
                Conversation.self,
                from: Data(payload.utf8)
            )
            event = .conversation(conversation)
        case .announcement:
            let payload = try container.decode(String.self, forKey: .payload)
            let announcement = try jsonDecoder.decode(
                Announcement.self,
                from: Data(payload.utf8)
            )
            event = .announcement(announcement)
        case .announcementReaction:
            let payload = try container.decode(String.self, forKey: .payload)
            let reaction = try jsonDecoder.decode(
                AnnouncementReaction.self,
                from: Data(payload.utf8)
            )
            event = .announcementReaction(reaction)
        case .announcementDelete:
            let payload = try container.decode(String.self, forKey: .payload)
            event = .announcementDelete(announcementID: .init(rawValue: payload))
        case .statusUpdate:
            let payload = try container.decode(String.self, forKey: .payload)
            let status = try jsonDecoder.decode(Status.self, from: Data(payload.utf8))
            event = .statusUpdate(status)
        case .notificationsMerged:
            event = .notificationsMerged
        case .encryptedMessage, .encryptedMessageLegacy:
            let payload = try container.decodeIfPresent(String.self, forKey: .payload)
            event = .encryptedMessage(payload: payload)
        default:
            let payload = try container.decodeIfPresent(String.self, forKey: .payload)
            event = .unknown(name: eventType.rawValue, payload: payload)
        }
    }
}

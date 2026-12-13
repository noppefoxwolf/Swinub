import Foundation
import SwinubCore
import Testing

@Suite
struct StreamingMessageTests {
    private func decode(_ json: String) throws -> StreamingMessage {
        try JSONDecoder().decode(StreamingMessage.self, from: Data(json.utf8))
    }

    @Test func announcementReactionCarriesPayload() throws {
        let message = try decode(
            #"{"stream":["user"],"event":"announcement.reaction","payload":"{\"name\":\"👍\",\"count\":3,\"announcement_id\":\"42\"}"}"#
        )
        guard case .announcementReaction(let reaction) = message.event else {
            Issue.record("Expected announcementReaction, got \(message.event)")
            return
        }
        #expect(reaction.name == "👍")
        #expect(reaction.count == 3)
        #expect(reaction.announcementID == Announcement.ID(rawValue: "42"))
    }

    @Test func announcementDeleteCarriesID() throws {
        let message = try decode(
            #"{"stream":["user"],"event":"announcement.delete","payload":"42"}"#
        )
        guard case .announcementDelete(let announcementID) = message.event else {
            Issue.record("Expected announcementDelete, got \(message.event)")
            return
        }
        #expect(announcementID == Announcement.ID(rawValue: "42"))
    }

    @Test func encryptedMessageCarriesPayload() throws {
        let message = try decode(
            #"{"stream":["user"],"event":"encryptedMessage","payload":"ciphertext"}"#
        )
        guard case .encryptedMessage(let payload) = message.event else {
            Issue.record("Expected encryptedMessage, got \(message.event)")
            return
        }
        #expect(payload == "ciphertext")
    }

    @Test func unknownEventKeepsNameAndPayload() throws {
        let message = try decode(
            #"{"stream":["future:stream"],"event":"future.event","payload":"{\"a\":1}"}"#
        )
        #expect(message.streams == [StreamKind(rawValue: "future:stream")])
        guard case .unknown(let name, let payload) = message.event else {
            Issue.record("Expected unknown, got \(message.event)")
            return
        }
        #expect(name == "future.event")
        #expect(payload == #"{"a":1}"#)
    }

    @Test func unknownEventWithoutPayload() throws {
        let message = try decode(
            #"{"stream":["user"],"event":"future.event"}"#
        )
        guard case .unknown(let name, let payload) = message.event else {
            Issue.record("Expected unknown, got \(message.event)")
            return
        }
        #expect(name == "future.event")
        #expect(payload == nil)
    }
}

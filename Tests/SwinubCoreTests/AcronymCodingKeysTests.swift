import Foundation
import Testing

@testable import SwinubCore

/// Acronym properties (`clientID`, `authorURL`, ...) must keep decoding the
/// snake_case wire keys even though `convertFromSnakeCase` produces the
/// camelCase form (`clientId`, `authorUrl`).
@Suite
struct AcronymCodingKeysTests {
    private func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601WithOptionalFractionalSeconds
        return decoder
    }

    @Test func application() throws {
        let json = """
            {"id":"1","name":"app","website":null,
             "redirect_uri":"urn:ietf:wg:oauth:2.0:oob",
             "client_id":"cid","client_secret":"secret","vapid_key":null}
            """
        let value = try decoder().decode(MastodonApplication.self, from: Data(json.utf8))
        #expect(value.clientID == "cid")
        #expect(value.redirectURI == "urn:ietf:wg:oauth:2.0:oob")
    }

    @Test func marker() throws {
        let json = #"{"last_read_id":"42","version":3,"updated_at":"2026-01-01T00:00:00Z"}"#
        let value = try decoder().decode(Marker.self, from: Data(json.utf8))
        #expect(value.lastReadID == "42")
    }

    @Test func reportAndFilterStatus() throws {
        let reportJSON = """
            {"id":"1","status_ids":["2"],"rule_ids":["3"],"collection_ids":["4"]}
            """
        let report = try decoder().decode(Report.self, from: Data(reportJSON.utf8))
        #expect(report.statusIDs?.first?.rawValue == "2")
        #expect(report.ruleIDs == ["3"])
        #expect(report.collectionIDs == ["4"])

        let filterStatus = try decoder().decode(
            FilterStatus.self, from: Data(#"{"id":"1","status_id":"2"}"#.utf8))
        #expect(filterStatus.statusID.rawValue == "2")
    }

    @Test func scheduledStatusParams() throws {
        let json = """
            {"text":"hi","media_ids":["1"],"in_reply_to_id":"2",
             "application_id":3,"quoted_status_id":"4"}
            """
        let params = try decoder().decode(
            ScheduledStatus.Params.self, from: Data(json.utf8))
        #expect(params.mediaIDs?.first?.rawValue == "1")
        #expect(params.inReplyToID?.rawValue == "2")
        #expect(params.applicationID == 3)
        #expect(params.quotedStatusID?.rawValue == "4")
    }

    @Test func notificationGroup() throws {
        let json = """
            {"group_key":"g","notifications_count":1,"type":"favourite",
             "most_recent_notification_id":"9","page_min_id":"8","page_max_id":"10",
             "sample_account_ids":["1"],"status_id":"2"}
            """
        let group = try decoder().decode(NotificationGroup.self, from: Data(json.utf8))
        #expect(group.mostRecentNotificationID == "9")
        #expect(group.pageMinID == "8")
        #expect(group.pageMaxID == "10")
        #expect(group.sampleAccountIDs.first?.rawValue == "1")
        #expect(group.statusID?.rawValue == "2")
    }

    @Test func previewCardAndTrendLink() throws {
        let cardJSON = """
            {"url":"https://example.com","title":"t","description":"d","type":"link",
             "author_name":"a","author_url":"https://example.com/a",
             "provider_name":"p","provider_url":"https://example.com/p",
             "html":"","width":1,"height":2,"image":null,
             "embed_url":"https://example.com/embed","blurhash":null}
            """
        let card = try decoder().decode(PreviewCard.self, from: Data(cardJSON.utf8))
        #expect(card.authorURL == "https://example.com/a")
        #expect(card.providerURL == "https://example.com/p")
        #expect(card.embedURL == "https://example.com/embed")

        let linkJSON = """
            {"url":"https://example.com","title":"t","description":"d","type":"link",
             "author_url":"https://example.com/a","history":[]}
            """
        let link = try decoder().decode(TrendLink.self, from: Data(linkJSON.utf8))
        #expect(link.authorURL == "https://example.com/a")
    }

    @Test func emojiReaction() throws {
        let json = """
            {"name":"wave","count":1,"account_ids":["1"],"me":true,
             "static_url":"https://example.com/static.png"}
            """
        let reaction = try decoder().decode(EmojiReaction.self, from: Data(json.utf8))
        #expect(reaction.accountIDs?.first?.rawValue == "1")
        #expect(reaction.staticURL?.absoluteString == "https://example.com/static.png")
    }
}

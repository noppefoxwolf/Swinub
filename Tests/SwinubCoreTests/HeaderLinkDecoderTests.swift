import Foundation
import RegexBuilder
import Testing

@testable import SwinubCore

@Suite
struct HeaderLinkDecoderTests {
    @Test func decode() async throws {
        let linkHeader =
            #"<https://mastodon.social/api/v1/timelines/home?limit=20&max_id=111109132778344003>; rel="next", <https://mastodon.social/api/v1/timelines/home?limit=20&min_id=111125014356913351>; rel="prev""#
        let cursors = ResponseHeaderLinkDecoder().decode(from: Data(linkHeader.utf8))
        #expect(cursors.0 == PreviousCursor(minID: "111125014356913351"))
        #expect(cursors.1 == NextCursor(maxID: "111109132778344003"))
    }

    @Test func decodeInvalidRelation() async throws {
        let linkHeader =
            #"<https://mastodon.social/api/v1/timelines/home?limit=20&max_id=111109132778344003>; rel="invalid""#
        let cursors = ResponseHeaderLinkDecoder().decode(from: Data(linkHeader.utf8))
        #expect(cursors.0 == nil)
        #expect(cursors.1 == nil)
    }

    @Test func blankData() async throws {
        let linkHeader = ""
        let cursors = ResponseHeaderLinkDecoder().decode(from: Data(linkHeader.utf8))
        #expect(cursors.0 == nil)
    }

    @Test func decodeOffsetLinks() {
        let linkHeader =
            #"<https://mastodon.social/api/v1/directory?offset=40&limit=20>; rel="next", <https://mastodon.social/api/v1/directory?offset=0&limit=20>; rel="prev""#
        let links = ResponseHeaderLinkDecoder().decodeLinks(from: linkHeader)
        #expect(links.next?.offset == 40)
        #expect(links.next?.offsetCursor == OffsetCursor(offset: 40))
        #expect(links.previous?.offset == 0)
        #expect(links.next?.queryValue(forName: "limit") == "20")
        #expect(
            links.next?.queryItems == [
                .init(name: "offset", value: "40"),
                .init(name: "limit", value: "20"),
            ]
        )
        // Offset endpoints have no max_id/min_id cursors.
        let cursors = ResponseHeaderLinkDecoder().decode(from: Data(linkHeader.utf8))
        #expect(cursors.previous == nil)
        #expect(cursors.next == nil)
    }

    @Test func decodeLinksWithExtraParameters() {
        let linkHeader =
            #"<https://mastodon.social/api/v2/search?q=swift&offset=20>; rel="next"; type="application/json""#
        let links = ResponseHeaderLinkDecoder().decodeLinks(from: linkHeader)
        #expect(links.next?.offset == 20)
        #expect(links.next?.queryValue(forName: "q") == "swift")
        #expect(links.previous == nil)
    }

    @Test func decodeLinksKeepsCursorQuery() {
        let linkHeader =
            #"<https://mastodon.social/api/v1/timelines/home?limit=20&max_id=111>; rel="next""#
        let links = ResponseHeaderLinkDecoder().decodeLinks(from: linkHeader)
        #expect(links.next?.maxID == "111")
        #expect(links.next?.nextCursor == NextCursor(maxID: "111"))
        #expect(links.next?.offset == nil)
    }
}

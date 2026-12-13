@testable import SwinubCore
import Foundation
import Testing

@Suite
struct FedibirdExtensionsTests {
    private var authorization: Authorization {
        Authorization(host: "fedibird.com", accountID: .init(rawValue: "account-1"), accessToken: "token")
    }

    @Test
    func keywordSubscriptionRequestAndDecode() throws {
        let endpoint = PostV1KeywordSubscriptions(keyword: "swift", authorization: authorization)
        #expect(endpoint.path == "/api/v1/keyword_subscribes")
        let json = #"{"id":"1","name":null,"keyword":"swift","exclude_keyword":null,"ignorecase":true,"regexp":false,"ignore_block":false,"disabled":false,"match_hashtags":true,"match_urls":false}"#
        let decoded = try endpoint.decode(Data(json.utf8))
        #expect(decoded.keyword == "swift")
        #expect(decoded.ignoreCase == true)
    }

    @Test
    func favouriteTagAndCircleDecode() throws {
        let tag = try GetV1FavouriteTags(authorization: authorization)
            .decode(Data(#"[{"id":"2","name":"fedibird","updated_at":"2026-01-02T03:04:05.678Z"}]"#.utf8))
        #expect(tag.first?.name == "fedibird")
        let circle = try PostV1Circles(title: "friends", authorization: authorization)
            .decode(Data(#"{"id":"3","title":"friends"}"#.utf8))
        #expect(circle.title == "friends")
    }

    @Test
    func groupTimelinePathAndQuery() {
        let endpoint = GetV1TimelinesGroup(id: .init(rawValue: "42"), limit: 10, authorization: authorization)
        #expect(endpoint.path == "/api/v1/timelines/group/42")
        #expect(endpoint.queryItems.contains(URLQueryItem(name: "limit", value: "10")))
    }

    @Test
    func emojiReactionEmojiDecode() throws {
        let decoded = try GetV1EmojiReactionsEmojis(authorization: authorization)
            .decode(Data(#"[{"name":"👍","domain":null,"custom":false,"count":5,"last_used_at":null}]"#.utf8))
        #expect(decoded.first?.count == 5)
    }
}

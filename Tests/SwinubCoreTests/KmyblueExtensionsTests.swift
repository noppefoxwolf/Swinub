import Foundation
import HTTPTypes
import Testing

@testable import SwinubCore

@Suite
struct KmyblueExtensionsTests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            accessToken: "token"
        )
    }

    @Test
    func antennaRequests() throws {
        let get = GetV1Antennas(authorization: authorization)
        #expect(get.method == .get)
        #expect(get.path == "/api/v1/antennas")

        let post = PostV1Antennas(title: "news", stl: true, authorization: authorization)
        #expect(post.method == .post)
        #expect(post.path == "/api/v1/antennas")

        let timeline = GetV1TimelinesAntenna(id: .init(rawValue: "24"), authorization: authorization)
        #expect(timeline.path == "/api/v1/timelines/antenna/24")

        let accounts = PostV1AntennaAccounts(
            id: .init(rawValue: "24"),
            accountIDs: [.init(rawValue: "1")],
            authorization: authorization
        )
        #expect(accounts.path == "/api/v1/antennas/24/accounts")

        let excludeTags = DeleteV1AntennaExcludeTags(
            id: .init(rawValue: "24"),
            tags: ["swift"],
            authorization: authorization
        )
        #expect(excludeTags.method == .delete)
        #expect(excludeTags.path == "/api/v1/antennas/24/exclude_tags")
    }

    @Test
    func decodeAntenna() throws {
        let endpoint = GetV1Antenna(id: .init(rawValue: "24"), authorization: authorization)
        let json = #"{"id":"24","title":"news","stl":true,"ltl":false,"insert_feeds":true,"with_media_only":false,"ignore_reblog":true,"accounts_count":3,"domains_count":1,"tags_count":2,"keywords_count":4,"favourite":true,"list":{"id":"5","title":"list"}}"#
        let antenna = try endpoint.decode(Data(json.utf8))
        #expect(antenna.id.rawValue == "24")
        #expect(antenna.accountsCount == 3)
        #expect(antenna.list?.id.rawValue == "5")
    }

    @Test
    func circleAndBookmarkCategoryRequests() {
        let circles = GetV1Circles(authorization: authorization)
        #expect(circles.path == "/api/v1/circles")

        let statuses = GetV1CircleStatuses(id: .init(rawValue: "3"), authorization: authorization)
        #expect(statuses.path == "/api/v1/circles/3/statuses")

        let categories = PostV1BookmarkCategories(title: "later", authorization: authorization)
        #expect(categories.method == .post)
        #expect(categories.path == "/api/v1/bookmark_categories")

        let add = PostV1BookmarkCategoryStatuses(
            id: .init(rawValue: "2"),
            statusIDs: [.init(rawValue: "10")],
            authorization: authorization
        )
        #expect(add.path == "/api/v1/bookmark_categories/2/statuses")
    }

    @Test
    func decodeCircleAndBookmarkCategory() throws {
        let circle = try GetV1Circle(id: .init(rawValue: "3"), authorization: authorization)
            .decode(Data(#"{"id":"3","title":"friends"}"#.utf8))
        #expect(circle.title == "friends")

        let category = try GetV1BookmarkCategory(id: .init(rawValue: "2"), authorization: authorization)
            .decode(Data(#"{"id":"2","title":"later"}"#.utf8))
        #expect(category.title == "later")
    }

    @Test
    func reactionDeckRequests() throws {
        let get = GetV1ReactionDeck(authorization: authorization)
        #expect(get.path == "/api/v1/reaction_deck")

        let post = PostV1ReactionDeck(emojis: ["igyo"], authorization: authorization)
        #expect(post.method == .post)
        let deck = try post.decode(Data(#"[{"name":"igyo","url":"https://example.com/igyo.png","static_url":"https://example.com/igyo-static.png","width":32,"height":32}]"#.utf8))
        #expect(deck.first?.name == "igyo")
        #expect(deck.first?.width == 32)
        #expect(deck.first?.staticURL?.absoluteString == "https://example.com/igyo-static.png")
    }

    @Test
    func listFavouriteAndStatusExtensionRequests() {
        let favourite = PostV1ListsFavourite(id: .init(rawValue: "5"), authorization: authorization)
        #expect(favourite.path == "/api/v1/lists/5/favourite")

        let referred = GetV1StatusesReferredBy(id: .init(rawValue: "10"), authorization: authorization)
        #expect(referred.path == "/api/v1/statuses/10/referred_by")

        let mentioned = GetV1StatusesMentionedBy(id: .init(rawValue: "10"), authorization: authorization)
        #expect(mentioned.path == "/api/v1/statuses/10/mentioned_by")

        let reactions = GetV1EmojiReactions(authorization: authorization)
        #expect(reactions.path == "/api/v1/emoji_reactions")
    }
}

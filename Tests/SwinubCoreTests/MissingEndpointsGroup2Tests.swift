@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct MissingEndpointsGroup2Tests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            accessToken: "token"
        )
    }

    @Test
    func featuredTagsRequests() throws {
        let get = GetV1AccountsFeaturedTags(id: .init(rawValue: "1"), authorization: authorization)
        #expect(get.method == .get)
        #expect(get.path == "/api/v1/accounts/1/featured_tags")

        let post = PostV1FeaturedTags(name: "swift", authorization: authorization)
        #expect(post.method == .post)
        #expect(post.path == "/api/v1/featured_tags")
        let body = try #require(post.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: String])
            #expect(dictionary["name"] == "swift")
        case .multipart:
            #expect(Bool(false))
        }

        let delete = DeleteV1FeaturedTag(id: .init(rawValue: "2"), authorization: authorization)
        #expect(delete.method == .delete)
        #expect(delete.path == "/api/v1/featured_tags/2")

        let suggestions = GetV1FeaturedTagsSuggestions(authorization: authorization)
        #expect(suggestions.path == "/api/v1/featured_tags/suggestions")
    }

    @Test
    func decodeFeaturedTag() throws {
        let endpoint = PostV1FeaturedTags(name: "swift", authorization: authorization)
        let json = #"{"id":"2","name":"swift","statuses_count":3,"last_status_at":null}"#
        let tag = try endpoint.decode(Data(json.utf8))
        #expect(tag.id.rawValue == "2")
        #expect(tag.statusesCount == 3)
        #expect(tag.lastStatusAt == nil)
    }

    @Test
    func endorsementsRequests() {
        let get = GetV1Endorsements(limit: 10, authorization: authorization)
        #expect(get.path == "/api/v1/endorsements")
        #expect(get.queryItems == [URLQueryItem(name: "limit", value: "10")])

        let pin = PostV1AccountsPin(id: .init(rawValue: "1"), authorization: authorization)
        #expect(pin.method == .post)
        #expect(pin.path == "/api/v1/accounts/1/pin")

        let unpin = PostV1AccountsUnpin(id: .init(rawValue: "1"), authorization: authorization)
        #expect(unpin.path == "/api/v1/accounts/1/unpin")
    }

    @Test
    func familiarFollowersAndNoteRequests() {
        let familiar = GetV1AccountsFamiliarFollowers(
            ids: [.init(rawValue: "1"), .init(rawValue: "2")],
            authorization: authorization
        )
        #expect(familiar.path == "/api/v1/accounts/familiar_followers")
        #expect(
            familiar.queryItems == [
                URLQueryItem(name: "id[]", value: "1"),
                URLQueryItem(name: "id[]", value: "2"),
            ]
        )

        let note = PostV1AccountsNote(
            id: .init(rawValue: "1"),
            comment: "memo",
            authorization: authorization
        )
        #expect(note.method == .post)
        #expect(note.path == "/api/v1/accounts/1/note")
    }

    @Test
    func registrationRequest() throws {
        let endpoint = PostV1Accounts(
            host: "example.com",
            appAccessToken: "app-token",
            username: "alice",
            email: "alice@example.com",
            password: "password",
            agreement: true,
            locale: "en"
        )
        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/accounts")
        #expect(endpoint.authorization?.accessToken == "app-token")

        let json = #"{"access_token":"t","token_type":"Bearer","scope":"read","created_at":1700000000}"#
        let token = try endpoint.decode(Data(json.utf8))
        #expect(token.accessToken == "t")
    }

    @Test
    func directoryAndSuggestionsRequests() {
        let directory = GetV1Directory(host: "example.com", limit: 20, order: .active, local: true)
        #expect(directory.path == "/api/v1/directory")
        #expect(
            directory.queryItems == [
                URLQueryItem(name: "limit", value: "20"),
                URLQueryItem(name: "order", value: "active"),
                URLQueryItem(name: "local", value: "true"),
            ]
        )

        let suggestions = GetV1Suggestions(limit: 5, authorization: authorization)
        #expect(suggestions.path == "/api/v1/suggestions")
        #expect(suggestions.queryItems == [URLQueryItem(name: "limit", value: "5")])

        let delete = DeleteV1Suggestion(id: .init(rawValue: "1"), authorization: authorization)
        #expect(delete.method == .delete)
        #expect(delete.path == "/api/v1/suggestions/1")
    }

    @Test
    func searchRequests() {
        let v2 = GetV2Search(query: "swift", type: .accounts, limit: 10, authorization: authorization)
        #expect(v2.path == "/api/v2/search")
        #expect(
            v2.queryItems == [
                URLQueryItem(name: "q", value: "swift"),
                URLQueryItem(name: "type", value: "accounts"),
                URLQueryItem(name: "limit", value: "10"),
            ]
        )

        let v1 = GetV1Search(query: "swift", resolve: true, authorization: authorization)
        #expect(v1.path == "/api/v1/search")
        #expect(
            v1.queryItems == [
                URLQueryItem(name: "q", value: "swift"),
                URLQueryItem(name: "resolve", value: "true"),
            ]
        )
    }
}

@testable import Swinub_Core
import Foundation
import HTTPTypes
import Testing

@Suite
struct FollowedTagsTests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            oauthToken: "token"
        )
    }

    @Test
    func decodeFollowedTags() throws {
        let json = """
        [
          {
            "name": "caturday",
            "url": "https://example.com/tags/caturday",
            "history": [],
            "following": true
          }
        ]
        """

        let endpoint = GetV1FollowedTags(authorization: authorization)
        let tags = try endpoint.decode(Data(json.utf8))

        #expect(tags.count == 1)
        #expect(tags.first?.name == "caturday")
        #expect(tags.first?.following == true)
    }

    @Test
    func getFollowedTagsRequest() {
        let endpoint = GetV1FollowedTags(
            authorization: authorization,
            maxID: "100",
            sinceID: "10",
            minID: "20",
            limit: 100
        )

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/followed_tags")
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "max_id", value: "100"),
            URLQueryItem(name: "since_id", value: "10"),
            URLQueryItem(name: "min_id", value: "20"),
            URLQueryItem(name: "limit", value: "100"),
        ])
    }

    @Test
    func postTagsFollowRequest() throws {
        let endpoint = PostV1TagsFollow(
            id: "caturday",
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/tags/caturday/follow")

        let json = """
        {
          "name": "caturday",
          "url": "https://example.com/tags/caturday",
          "history": [],
          "following": true
        }
        """
        let tag = try endpoint.decode(Data(json.utf8))
        #expect(tag.name == "caturday")
        #expect(tag.following == true)
    }

    @Test
    func postTagsUnfollowRequest() throws {
        let endpoint = PostV1TagsUnfollow(
            id: "caturday",
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/tags/caturday/unfollow")

        let json = """
        {
          "name": "caturday",
          "url": "https://example.com/tags/caturday",
          "history": [],
          "following": false
        }
        """
        let tag = try endpoint.decode(Data(json.utf8))
        #expect(tag.name == "caturday")
        #expect(tag.following == false)
    }
}

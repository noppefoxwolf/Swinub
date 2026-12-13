@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct MissingEndpointsTests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            oauthToken: "token"
        )
    }

    @Test
    func conversationsRequests() {
        let get = GetV1Conversations(authorization: authorization, limit: 20)
        #expect(get.method == .get)
        #expect(get.path == "/api/v1/conversations")
        #expect(get.queryItems == [URLQueryItem(name: "limit", value: "20")])

        let delete = DeleteV1Conversation(
            id: .init(rawValue: "1"),
            authorization: authorization
        )
        #expect(delete.method == .delete)
        #expect(delete.path == "/api/v1/conversations/1")

        let read = PostV1ConversationsRead(
            id: .init(rawValue: "1"),
            authorization: authorization
        )
        #expect(read.method == .post)
        #expect(read.path == "/api/v1/conversations/1/read")
    }

    @Test
    func decodeDomainBlocks() throws {
        let endpoint = GetV1DomainBlocks(authorization: authorization)
        let domains = try endpoint.decode(Data(#"["example.com","example.org"]"#.utf8))
        #expect(domains == ["example.com", "example.org"])
        #expect(endpoint.path == "/api/v1/domain_blocks")
    }

    @Test
    func domainBlockRequests() throws {
        let post = PostV1DomainBlocks(domain: "example.com", authorization: authorization)
        #expect(post.method == .post)
        let body = try #require(post.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: String])
            #expect(dictionary["domain"] == "example.com")
        case .multipart:
            #expect(Bool(false))
        }

        let delete = DeleteV1DomainBlocks(domain: "example.com", authorization: authorization)
        #expect(delete.method == .delete)
        #expect(delete.path == "/api/v1/domain_blocks")
    }

    @Test
    func notificationsRequests() {
        let clear = PostV1NotificationsClear(authorization: authorization)
        #expect(clear.method == .post)
        #expect(clear.path == "/api/v1/notifications/clear")

        let dismiss = PostV1NotificationsDismiss(
            id: .init(rawValue: "1"),
            authorization: authorization
        )
        #expect(dismiss.method == .post)
        #expect(dismiss.path == "/api/v1/notifications/dismiss")
    }

    @Test
    func pollAndPushRequests() {
        let poll = GetV1Polls(id: .init(rawValue: "1"), authorization: authorization)
        #expect(poll.method == .get)
        #expect(poll.path == "/api/v1/polls/1")

        let push = DeleteV1PushSubscription(authorization: authorization)
        #expect(push.method == .delete)
        #expect(push.path == "/api/v1/push/subscription")
    }

    @Test
    func putMediaRequest() throws {
        let endpoint = PutV1Media(
            id: .init(rawValue: "1"),
            description: "alt text",
            focusX: 0.5,
            focusY: -0.5,
            authorization: authorization
        )
        #expect(endpoint.method == .put)
        #expect(endpoint.path == "/api/v1/media/1")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["description"] as? String == "alt text")
            #expect(dictionary["focus"] as? String == "0.5,-0.5")
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func announcementsRequests() {
        let dismiss = PostV1AnnouncementsDismiss(
            id: .init(rawValue: "1"),
            authorization: authorization
        )
        #expect(dismiss.method == .post)
        #expect(dismiss.path == "/api/v1/announcements/1/dismiss")

        let put = PutV1AnnouncementsReactions(
            id: .init(rawValue: "1"),
            name: "👍",
            authorization: authorization
        )
        #expect(put.method == .put)
        #expect(put.path.hasPrefix("/api/v1/announcements/1/reactions/"))

        let delete = DeleteV1AnnouncementsReactions(
            id: .init(rawValue: "1"),
            name: "👍",
            authorization: authorization
        )
        #expect(delete.method == .delete)
    }
}

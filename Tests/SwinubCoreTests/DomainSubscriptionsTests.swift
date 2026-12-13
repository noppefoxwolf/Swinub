@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct DomainSubscriptionsTests {
    private var authorization: Authorization {
        Authorization(
            host: "fedibird.com",
            accountID: .init(rawValue: "account-1"),
            accessToken: "token"
        )
    }

    @Test
    func decodeDomainSubscribeWithIntegerListID() throws {
        let json = """
        {
          "id": "101",
          "list_id": 13585,
          "domain": "mastodon.social",
          "updated_at": "2026-01-02T03:04:05.678Z"
        }
        """

        let endpoint = PostV1DomainSubscriptions(
            domain: "mastodon.social",
            listID: .init(rawValue: "13585"),
            authorization: authorization
        )
        let subscribe = try endpoint.decode(Data(json.utf8))
        #expect(subscribe.id == .init(rawValue: "101"))
        #expect(subscribe.listID == .init(rawValue: "13585"))
        #expect(subscribe.domain == "mastodon.social")
    }

    @Test
    func decodeDomainSubscribeWithStringListID() throws {
        let json = """
        {
          "id": "102",
          "list_id": "13585",
          "domain": "fedibird.com",
          "updated_at": "2026-01-02T03:04:05.678Z"
        }
        """

        let endpoint = GetV1DomainSubscriptions(authorization: authorization)
        let subscribes = try endpoint.decode(Data("[\(json)]".utf8))
        #expect(subscribes.count == 1)
        #expect(subscribes[0].id == .init(rawValue: "102"))
        #expect(subscribes[0].listID == .init(rawValue: "13585"))
        #expect(subscribes[0].domain == "fedibird.com")
    }

    @Test
    func decodeDomainSubscribeWithNullListID() throws {
        let json = """
        {
          "id": "103",
          "list_id": null,
          "domain": "example.com",
          "updated_at": "2026-01-02T03:04:05.678Z"
        }
        """

        let endpoint = PostV1DomainSubscriptions(
            domain: "example.com",
            authorization: authorization
        )
        let subscribe = try endpoint.decode(Data(json.utf8))
        #expect(subscribe.id == .init(rawValue: "103"))
        #expect(subscribe.listID == nil)
        #expect(subscribe.domain == "example.com")
    }

    @Test
    func getDomainSubscriptionsRequest() {
        let endpoint = GetV1DomainSubscriptions(authorization: authorization)

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/domain_subscribes")
    }

    @Test
    func postDomainSubscriptionsRequestWithAllParameters() throws {
        let endpoint = PostV1DomainSubscriptions(
            domain: "mastodon.social",
            listID: .init(rawValue: "13585"),
            excludeReblog: false,
            mediaOnly: true,
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/domain_subscribes")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["domain"] as? String == "mastodon.social")
            #expect(dictionary["list_id"] as? String == "13585")
            #expect(dictionary["exclude_reblog"] as? Bool == false)
            #expect(dictionary["media_only"] as? Bool == true)
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func postDomainSubscriptionsRequestWithDomainOnly() throws {
        let endpoint = PostV1DomainSubscriptions(
            domain: "mastodon.social",
            authorization: authorization
        )

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["domain"] as? String == "mastodon.social")
            #expect(dictionary["list_id"] == nil)
            #expect(dictionary["exclude_reblog"] == nil)
            #expect(dictionary["media_only"] == nil)
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func deleteDomainSubscribeRequest() throws {
        let endpoint = DeleteV1DomainSubscription(
            id: .init(rawValue: "101"),
            authorization: authorization
        )

        #expect(endpoint.method == .delete)
        #expect(endpoint.path == "/api/v1/domain_subscribes/101")

        _ = try endpoint.decode(Data("{}".utf8))
    }
}

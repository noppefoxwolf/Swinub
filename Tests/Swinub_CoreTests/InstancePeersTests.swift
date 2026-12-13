import Foundation
import HTTPTypes
import Testing

@testable import Swinub_Core

@Suite
struct InstancePeersTests {
    @Test func requestDefaults() async throws {
        let request = GetV1InstancePeers(host: "mastodon.social")
        #expect(request.method == .get)
        #expect(request.authority == "mastodon.social")
        #expect(request.path == "/api/v1/instance/peers")
        #expect(request.authorization == nil)
        #expect(try request.url.absoluteString == "https://mastodon.social/api/v1/instance/peers")

        let (httpRequest, body) = try await request.makeHTTPRequest()
        #expect(httpRequest.method == .get)
        #expect(httpRequest.headerFields[.authorization] == nil)
        #expect(body.isEmpty)
    }

    @Test func requestWithAuthorization() async throws {
        let authorization = Authorization(
            host: "mastodon.social",
            accountID: Account.ID(rawValue: "1"),
            oauthToken: "test-token",
            userAgent: "SwinubTests"
        )
        let request = GetV1InstancePeers(
            host: "mastodon.social",
            authorization: authorization
        )
        let (httpRequest, _) = try await request.makeHTTPRequest()
        #expect(httpRequest.headerFields[.authorization] == "Bearer test-token")
        #expect(httpRequest.headerFields[.userAgent] == "SwinubTests")
    }

    @Test func decodeResponse() throws {
        let json = """
        [
            "mastodon.social",
            "fedibird.com",
            "mstdn.jp"
        ]
        """
        let data = try #require(json.data(using: .utf8))
        let request = GetV1InstancePeers(host: "mastodon.social")
        let peers = try request.decode(data)
        #expect(peers == ["mastodon.social", "fedibird.com", "mstdn.jp"])
    }
}

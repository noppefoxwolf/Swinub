import Foundation
import HTTPTypes
import SwinubCore
import Testing

@Suite
struct StreamingRequestTests {
    @Test func authorizationGoesInBearerHeaderNotQuery() throws {
        var request = ConnectV1Streaming(stream: .user, host: "example.com")
        request.authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "secret-token",
            userAgent: "TestAgent/1.0"
        )

        #expect(request.headerFields[.authorization] == "Bearer secret-token")
        #expect(request.headerFields[.userAgent] == "TestAgent/1.0")
        #expect(!request.queryItems.contains { $0.name == "access_token" })
        #expect(request.queryItems.contains(URLQueryItem(name: "stream", value: "user")))
    }

    @Test func unauthorizedRequestHasNoAuthorizationHeader() {
        let request = ConnectV1Streaming(stream: .public, host: "example.com")
        #expect(request.headerFields[.authorization] == nil)
        #expect(request.queryItems == [URLQueryItem(name: "stream", value: "public")])
    }

    @Test func multiplexedRequestHasNoStreamQuery() {
        let authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "secret-token"
        )
        let request = ConnectV1Streaming(authorization: authorization)
        #expect(request.host == "example.com")
        #expect(request.queryItems.isEmpty)
        #expect(request.headerFields[.authorization] == "Bearer secret-token")
    }

    @Test func explicitStreamingHostIsPreservedOverAuthorizationHost() {
        let authorization = Authorization(
            host: "mastodon.social",
            accountID: .init(rawValue: "1"),
            accessToken: "secret-token"
        )
        let request = ConnectV1Streaming(
            host: "streaming.mastodon.social",
            authorization: authorization
        )
        #expect(request.host == "streaming.mastodon.social")
        #expect(request.headerFields[.authorization] == "Bearer secret-token")
        #expect(request.queryItems.isEmpty)
    }

    @Test func streamingCommandEncodesSubscribeAndUnsubscribe() throws {
        func jsonObject(_ command: StreamingCommand) throws -> [String: String] {
            let data = try JSONEncoder().encode(command)
            return try #require(
                JSONSerialization.jsonObject(with: data) as? [String: String]
            )
        }

        #expect(
            try jsonObject(.subscribe(.user)) == [
                "type": "subscribe",
                "stream": "user",
            ]
        )
        #expect(
            try jsonObject(.subscribe(.hashtagLocal(tag: "swift"))) == [
                "type": "subscribe",
                "stream": "hashtag:local",
                "tag": "swift",
            ]
        )
        #expect(
            try jsonObject(.subscribe(.list(id: "42"))) == [
                "type": "subscribe",
                "stream": "list",
                "list": "42",
            ]
        )
        #expect(
            try jsonObject(.unsubscribe(.publicLocal)) == [
                "type": "unsubscribe",
                "stream": "public:local",
            ]
        )
    }
}

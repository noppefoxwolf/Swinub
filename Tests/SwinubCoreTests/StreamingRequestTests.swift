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
}

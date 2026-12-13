import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore
import Testing

@testable import _Swinub_Foundation

@Suite
struct TransportTests {
    /// The transport branches on body emptiness, not on the HTTP method, so
    /// a body-carrying DELETE is sent with an upload task instead of having
    /// its body dropped by `data(for:)`.
    ///
    /// This tests the branching decision plus the DELETE endpoint's body
    /// rather than stubbing URLProtocol, which is not reliably available
    /// for upload tasks in the Linux Foundation implementation used by CI.
    @Test func bodyCarryingDeleteUsesUpload() async throws {
        let authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "token"
        )
        let request = DeleteV1ListsAccounts(
            listID: .init(rawValue: "10"),
            accountIDs: [.init(rawValue: "1"), .init(rawValue: "2")],
            authorization: authorization
        )
        let (httpRequest, data) = try await request.makeHTTPRequest()
        #expect(httpRequest.method == .delete)
        #expect(!data.isEmpty)
        #expect(shouldUploadBody(data))

        let object = try #require(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )
        #expect(object["account_ids"] as? [String] == ["1", "2"])
    }

    @Test func emptyBodyDoesNotUseUpload() async throws {
        let authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "token"
        )
        let request = GetV1TimelinesHome(authorization: authorization)
        let (_, data) = try await request.makeHTTPRequest()
        #expect(data.isEmpty)
        #expect(!shouldUploadBody(data))
    }

    @Test func streamingURLRequestCarriesBearerHeaderAndNoTokenQuery() throws {
        var request = ConnectV1Streaming(stream: .user, host: "example.com")
        request.authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "secret-token",
            userAgent: "TestAgent/1.0"
        )

        let urlRequest = try request.makeURLRequest()
        #expect(
            urlRequest.value(forHTTPHeaderField: "Authorization") == "Bearer secret-token"
        )
        #expect(urlRequest.value(forHTTPHeaderField: "User-Agent") == "TestAgent/1.0")
        let url = try #require(urlRequest.url)
        #expect(url.scheme == "wss")
        #expect(!url.absoluteString.contains("secret-token"))
        #expect(url.absoluteString.contains("stream=user"))
    }
}

@Suite
struct StreamingDecodeTests {
    private actor MessageQueue {
        private var messages: [String?]

        init(_ messages: [String?]) {
            self.messages = messages
        }

        func next() throws -> String? {
            guard !messages.isEmpty else {
                throw URLError(.networkConnectionLost)
            }
            return messages.removeFirst()
        }
    }

    @Test func undecodableAndBinaryMessagesAreSkipped() async throws {
        let request = ConnectV1Streaming(stream: .public, host: "example.com")
        let queue = MessageQueue([
            nil,  // binary message
            "not json",
            #"{"stream":["public"],"event":"unknown.event","payload":"{}"}"#,
        ])

        let message = try await nextStreamingMessage(request: request) {
            try await queue.next()
        }
        guard case .unknown(let name, let payload) = message.event else {
            Issue.record("Expected an unknown event, got \(message.event)")
            return
        }
        #expect(name == "unknown.event")
        #expect(payload == "{}")
    }

    @Test func receiveErrorEndsStreamWithThrow() async {
        let request = ConnectV1Streaming(stream: .public, host: "example.com")
        let queue = MessageQueue(["not json"])

        await #expect(throws: URLError.self) {
            _ = try await nextStreamingMessage(request: request) {
                try await queue.next()
            }
        }
    }
}

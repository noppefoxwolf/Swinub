import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import HTTPTypes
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


@Suite
struct TransportResponseTests {
    private var authorization: Authorization {
        Authorization(host: "example.com", accountID: .init(rawValue: "1"), accessToken: "token")
    }

    private func httpResponse(
        code: Int,
        headers: [(HTTPField.Name, String)] = []
    ) -> HTTPResponse {
        var fields = HTTPFields()
        for (name, value) in headers {
            fields[name] = value
        }
        return HTTPResponse(status: .init(code: code), headerFields: fields)
    }

    /// A 204 with no body must not fail an `EmptyResponse` endpoint.
    @Test func emptyBody204DecodesAsEmptyResponse() throws {
        let request = DeleteV1Statuses(id: .init(rawValue: "10"), authorization: authorization)
        let (response, httpResponse) = try decodeTransportResponse(
            for: request,
            data: Data(),
            httpResponse: httpResponse(code: 204)
        )
        #expect(response == EmptyResponse())
        #expect(httpResponse.status.code == 204)
    }

    @Test func emptyObject200DecodesAsEmptyResponse() throws {
        let request = DeleteV1List(id: .init(rawValue: "10"), authorization: authorization)
        let (response, _) = try decodeTransportResponse(
            for: request,
            data: Data("{}".utf8),
            httpResponse: httpResponse(code: 200)
        )
        #expect(response == EmptyResponse())
    }

    @Test func serverErrorJSONThrowsSwinubErrorWithMastodonError() throws {
        let request = GetV1TimelinesHome(authorization: authorization)
        do {
            _ = try decodeTransportResponse(
                for: request,
                data: Data(#"{"error":"Record not found"}"#.utf8),
                httpResponse: httpResponse(code: 404)
            )
            Issue.record("Expected decodeTransportResponse to throw")
        } catch let error as SwinubError {
            #expect(error.httpResponse.status.code == 404)
            let mastodonError = try #require(error.error as? MastodonError)
            #expect(mastodonError.error == "Record not found")
        }
    }

    /// The 429 handler path: rate-limit headers stay readable from the
    /// `HTTPResponse` carried by the thrown `SwinubError`.
    @Test func rateLimitedErrorExposesRateLimit() throws {
        let request = GetV1TimelinesHome(authorization: authorization)
        do {
            _ = try decodeTransportResponse(
                for: request,
                data: Data(#"{"error":"Too many requests"}"#.utf8),
                httpResponse: httpResponse(code: 429, headers: [
                    (.limit, "300"),
                    (.remaining, "0"),
                    (.reset, "2026-12-13T12:00:00.000Z"),
                ])
            )
            Issue.record("Expected decodeTransportResponse to throw")
        } catch let error as SwinubError {
            let rateLimit = try #require(error.httpResponse.rateLimit)
            #expect(rateLimit.limit == 300)
            #expect(rateLimit.remaining == 0)
            #expect(rateLimit.reset == Date(timeIntervalSince1970: 1_797_163_200))
        }
    }

    @Test func plainTextErrorBecomesMessageError() throws {
        let request = GetV1TimelinesHome(authorization: authorization)
        do {
            _ = try decodeTransportResponse(
                for: request,
                data: Data("upstream unavailable".utf8),
                httpResponse: httpResponse(code: 502, headers: [(.contentType, "text/plain")])
            )
            Issue.record("Expected decodeTransportResponse to throw")
        } catch let error as SwinubError {
            let messageError = try #require(error.error as? MessageError)
            #expect(messageError.errorDescription == "upstream unavailable")
        }
    }

    @Test func htmlErrorBecomesServiceUnavailable() throws {
        let request = GetV1TimelinesHome(authorization: authorization)
        do {
            _ = try decodeTransportResponse(
                for: request,
                data: Data("<html><body>Bad Gateway</body></html>".utf8),
                httpResponse: httpResponse(code: 502, headers: [(.contentType, "text/html")])
            )
            Issue.record("Expected decodeTransportResponse to throw")
        } catch let error as SwinubError {
            let messageError = try #require(error.error as? MessageError)
            #expect(messageError.errorDescription == "Service Unavailable")
        }
    }

    /// A successful status with an undecodable body is a decoding failure,
    /// wrapped with the response so callers can tell it apart from a
    /// server rejection.
    @Test func undecodableSuccessBodyThrowsSwinubError() {
        let request = GetV1TimelinesHome(authorization: authorization)
        #expect(throws: SwinubError.self) {
            _ = try decodeTransportResponse(
                for: request,
                data: Data("not json".utf8),
                httpResponse: httpResponse(code: 200)
            )
        }
    }
}

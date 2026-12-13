import Foundation
import Testing

@testable import SwinubCore

@Suite
struct EmptyResponseTests {
    private var authorization: Authorization {
        Authorization(host: "example.com", accountID: .init(rawValue: "1"), accessToken: "token")
    }

    @Test func decodesEmptyObject() throws {
        let request = DeleteV1Statuses(id: .init(rawValue: "10"), authorization: authorization)
        #expect(try request.decode(Data("{}".utf8)) == EmptyResponse())
    }

    /// Some servers answer empty-body endpoints with 204 and no body.
    @Test func decodesEmptyBody() throws {
        let request = DeleteV1Statuses(id: .init(rawValue: "10"), authorization: authorization)
        #expect(try request.decode(Data()) == EmptyResponse())
        #expect(try request.decode(Data(" \n".utf8)) == EmptyResponse())
    }

    @Test func ignoresExtraKeys() throws {
        let request = DeleteV1List(id: .init(rawValue: "10"), authorization: authorization)
        #expect(try request.decode(Data(#"{"unexpected":true}"#.utf8)) == EmptyResponse())
    }

    /// The empty-body normalization is scoped to `EmptyResponse`: an empty
    /// body for an endpoint with real fields still fails to decode.
    @Test func emptyBodyStillFailsForNonEmptyResponse() {
        let request = GetV1TimelinesHome(authorization: authorization)
        do {
            _ = try request.decode(Data())
            Issue.record("Expected decoding an empty body to throw")
        } catch {
            // Expected.
        }
    }
}

import Foundation
import HTTPTypes
import Testing

@testable import SwinubCore

@Suite
struct RateLimitTests {
    private func response(_ headers: [(HTTPField.Name, String)]) -> HTTPResponse {
        var fields = HTTPFields()
        for (name, value) in headers {
            fields[name] = value
        }
        return HTTPResponse(status: .init(code: 200), headerFields: fields)
    }

    @Test func parsesAllHeaders() throws {
        let httpResponse = response([
            (.limit, "300"),
            (.remaining, "299"),
            (.reset, "2026-12-13T12:00:00.000Z"),
        ])
        let rateLimit = try #require(httpResponse.rateLimit)
        #expect(rateLimit.limit == 300)
        #expect(rateLimit.remaining == 299)
        #expect(rateLimit.reset == Date(timeIntervalSince1970: 1_797_163_200))
    }

    @Test func parsesResetWithoutFractionalSeconds() throws {
        let httpResponse = response([(.reset, "2026-12-13T12:00:00Z")])
        let rateLimit = try #require(httpResponse.rateLimit)
        #expect(rateLimit.limit == nil)
        #expect(rateLimit.remaining == nil)
        #expect(rateLimit.reset == Date(timeIntervalSince1970: 1_797_163_200))
    }

    /// Some compatible servers send epoch seconds instead of ISO 8601.
    @Test func parsesEpochReset() throws {
        let httpResponse = response([(.remaining, "0"), (.reset, "1797163200")])
        let rateLimit = try #require(httpResponse.rateLimit)
        #expect(rateLimit.remaining == 0)
        #expect(rateLimit.reset == Date(timeIntervalSince1970: 1_797_163_200))
    }

    @Test func nilWhenNoRateLimitHeaders() {
        #expect(response([]).rateLimit == nil)
    }

    @Test func unparseableFieldIsNilButOthersSurvive() throws {
        let httpResponse = response([(.limit, "many"), (.remaining, "12")])
        let rateLimit = try #require(httpResponse.rateLimit)
        #expect(rateLimit.limit == nil)
        #expect(rateLimit.remaining == 12)
        #expect(rateLimit.reset == nil)
    }
}

@testable import SwinubCore
import Testing
import Foundation

@Suite
struct PostV1StatusesTests {
    @Test
    func parameters() throws {
        let parameters = PostV1Statuses.Parameters()
        let authorization = Authorization(host: "", accountID: .init(rawValue: ""), accessToken: "")
        let endpoint = PostV1Statuses(parameters: parameters, authorization: authorization)
        let body = endpoint.body
        switch body {
        case .json(let jsonBody):
            let jsonData = jsonBody
            let jsonString = String(data: jsonData, encoding: .utf8)!
            #expect(!jsonString.contains("media_ids"))
        case .multipart:
            #expect(Bool(false))
        default:
            #expect(Bool(false))
        }
    }

    @Test
    func fedibirdQuoteParameter() throws {
        var parameters = PostV1Statuses.Parameters()
        parameters.quote = .fedibird(.init(rawValue: "fedibird-quote"))
        let authorization = Authorization(host: "", accountID: .init(rawValue: ""), accessToken: "")
        let endpoint = PostV1Statuses(parameters: parameters, authorization: authorization)
        let body = endpoint.body
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["quote_id"] as? String == "fedibird-quote")
            #expect(dictionary["quoted_status_id"] == nil)
        case .multipart:
            #expect(Bool(false))
        default:
            #expect(Bool(false))
        }
    }

    @Test
    func mastodonQuoteParameter() throws {
        var parameters = PostV1Statuses.Parameters()
        parameters.quote = .mastodon(.init(rawValue: "mastodon-quote"))
        let authorization = Authorization(host: "", accountID: .init(rawValue: ""), accessToken: "")
        let endpoint = PostV1Statuses(parameters: parameters, authorization: authorization)
        let body = endpoint.body
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["quote_id"] == nil)
            #expect(dictionary["quoted_status_id"] as? String == "mastodon-quote")
        case .multipart:
            #expect(Bool(false))
        default:
            #expect(Bool(false))
        }
    }

    @Test
    func pollMultiple() throws {
        let authorization = Authorization(host: "", accountID: .init(rawValue: ""), accessToken: "")

        var parameters = PostV1Statuses.Parameters()
        parameters.pollOptions = ["a", "b"]
        parameters.pollExpiresIn = 3600
        // Single-choice is the default.
        var endpoint = PostV1Statuses(parameters: parameters, authorization: authorization)
        var dictionary = try pollDictionary(from: endpoint)
        #expect(dictionary["multiple"] as? Bool == false)

        parameters.pollMultiple = true
        endpoint = PostV1Statuses(parameters: parameters, authorization: authorization)
        dictionary = try pollDictionary(from: endpoint)
        #expect(dictionary["multiple"] as? Bool == true)
        #expect(dictionary["options"] as? [String] == ["a", "b"])
    }

    private func pollDictionary(from endpoint: PostV1Statuses) throws -> [String: Any] {
        guard case .json(let jsonBody) = endpoint.body else {
            Issue.record("Expected a JSON body")
            return [:]
        }
        let body = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
        return try #require(body["poll"] as? [String: Any])
    }
}

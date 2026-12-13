import Foundation
import HTTPTypes
import Testing

@testable import SwinubCore

@Suite
struct RequestTests {
    @Test func convertURL() async throws {
        struct MockRequest: HTTPEndpointRequest, Sendable {
            struct Response: Codable {}

            var method: HTTPRequest.Method = .get

            var authority: String = "pokemon.mastportal.info/"

            var path: String = "/api/v1/timelines/home"
        }

        _ = try MockRequest().url
    }

    @Test func uRLComponentIssue() async throws {
        var urlComponents = URLComponents()
        urlComponents.scheme = "https"
        urlComponents.host = "pokemon.mastportal.info/"
        if #available(iOS 17, macOS 14, *) {
            #expect(urlComponents.url == nil)
        } else {
            #expect(urlComponents.url == URL(string: "https:")!)
        }
    }
}

extension RequestTests {
    @Test func mapForwardsQueryItemsAndRelaxesResponse() throws {
        struct BaseRequest: HTTPEndpointRequest, Sendable {
            struct Response: Decodable, Sendable {
                let value: Int
            }

            var method: HTTPRequest.Method = .get
            var authority: String = "example.com"
            var path: String = "/api/v1/example"
            var queryItems: [URLQueryItem] = [
                URLQueryItem(name: "limit", value: "20")
            ]
        }

        // The mapped response only needs to be Decodable, not Codable.
        struct MappedResponse: Decodable, Sendable {
            let doubled: Int
        }

        let mapped = BaseRequest().map { MappedResponse(doubled: $0.value * 2) }
        #expect(mapped.queryItems == [URLQueryItem(name: "limit", value: "20")])
        #expect(mapped.method == .get)
        #expect(mapped.path == "/api/v1/example")
        let response = try mapped.decode(Data(#"{"value":21}"#.utf8))
        #expect(response.doubled == 42)
    }
}

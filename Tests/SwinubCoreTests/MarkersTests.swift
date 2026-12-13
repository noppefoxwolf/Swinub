@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct MarkersTests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            accessToken: "token"
        )
    }

    @Test
    func decodeMarkers() throws {
        let json = """
        {
          "home": {
            "last_read_id": "103194548",
            "version": 42,
            "updated_at": "2026-12-13T00:42:00.000Z"
          },
          "notifications": {
            "last_read_id": "12345",
            "version": 7,
            "updated_at": "2026-12-13T00:43:00.000Z"
          }
        }
        """

        let endpoint = GetV1Markers(
            timelines: [.home, .notifications],
            authorization: authorization
        )
        let markers = try endpoint.decode(Data(json.utf8))

        #expect(markers["home"]?.lastReadID == "103194548")
        #expect(markers["home"]?.version == 42)
        #expect(markers["notifications"]?.lastReadID == "12345")
        #expect(markers["notifications"]?.version == 7)
    }

    @Test
    func getMarkersRequest() {
        let endpoint = GetV1Markers(
            timelines: [.home, .notifications],
            authorization: authorization
        )

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/markers")
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "timeline[]", value: "home"),
            URLQueryItem(name: "timeline[]", value: "notifications"),
        ])
    }

    @Test
    func postMarkersRequest() throws {
        let endpoint = PostV1Markers(
            homeLastReadID: "103194548",
            notificationsLastReadID: "12345",
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/markers")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            let home = try #require(dictionary["home"] as? [String: String])
            #expect(home["last_read_id"] == "103194548")
            let notifications = try #require(
                dictionary["notifications"] as? [String: String]
            )
            #expect(notifications["last_read_id"] == "12345")
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func postMarkersRequestHomeOnly() throws {
        let endpoint = PostV1Markers(
            homeLastReadID: "103194548",
            authorization: authorization
        )

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["home"] != nil)
            #expect(dictionary["notifications"] == nil)
        case .multipart:
            #expect(Bool(false))
        }
    }
}

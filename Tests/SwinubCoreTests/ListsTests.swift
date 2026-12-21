@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct ListsTests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            accessToken: "token"
        )
    }

    @Test
    func decodeList() throws {
        let json = """
        {
          "id": "13585",
          "title": "Friends",
          "replies_policy": "list",
          "exclusive": true
        }
        """

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let list = try decoder.decode(List.self, from: Data(json.utf8))
        #expect(list.id == .init(rawValue: "13585"))
        #expect(list.title == "Friends")
        #expect(list.repliesPolicy == "list")
        #expect(list.repliesPolicyValue == .list)
        #expect(list.exclusive == true)
    }

    @Test
    func decodeListWithoutOptionalFields() throws {
        let json = """
        {
          "id": "13585",
          "title": "Legacy List"
        }
        """

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let list = try decoder.decode(List.self, from: Data(json.utf8))
        #expect(list.id == .init(rawValue: "13585"))
        #expect(list.title == "Legacy List")
        #expect(list.repliesPolicy == nil)
        #expect(list.repliesPolicyValue == nil)
        #expect(list.exclusive == nil)
    }

    @Test
    func getListsRequest() {
        let endpoint = GetV1Lists(authorization: authorization)

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/lists")
    }

    @Test
    func getListRequest() {
        let endpoint = GetV1List(
            id: .init(rawValue: "13585"),
            authorization: authorization
        )

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/lists/13585")
    }

    @Test
    func postListsRequest() throws {
        let endpoint = PostV1List(
            title: "Friends",
            repliesPolicy: .followed,
            exclusive: true,
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/lists")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["title"] as? String == "Friends")
            #expect(dictionary["replies_policy"] as? String == "followed")
            #expect(dictionary["exclusive"] as? Bool == true)
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func putListRequest() throws {
        let endpoint = PutV1List(
            id: .init(rawValue: "13585"),
            title: "Close Friends",
            repliesPolicy: List.RepliesPolicy.none,
            exclusive: false,
            authorization: authorization
        )

        #expect(endpoint.method == .put)
        #expect(endpoint.path == "/api/v1/lists/13585")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["title"] as? String == "Close Friends")
            #expect(dictionary["replies_policy"] as? String == "none")
            #expect(dictionary["exclusive"] as? Bool == false)
        case .multipart:
            #expect(Bool(false))
        }
    }

    @Test
    func deleteListRequest() throws {
        let endpoint = DeleteV1List(
            id: .init(rawValue: "13585"),
            authorization: authorization
        )

        #expect(endpoint.method == .delete)
        #expect(endpoint.path == "/api/v1/lists/13585")

        _ = try endpoint.decode(Data("{}".utf8))
    }

    @Test
    func getListAccountsRequest() {
        let endpoint = GetV1ListsAccounts(
            id: .init(rawValue: "13585"),
            maxID: .init(rawValue: "100"),
            sinceID: .init(rawValue: "10"),
            minID: .init(rawValue: "20"),
            limit: 80,
            authorization: authorization
        )

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/lists/13585/accounts")
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "max_id", value: "100"),
            URLQueryItem(name: "since_id", value: "10"),
            URLQueryItem(name: "min_id", value: "20"),
            URLQueryItem(name: "limit", value: "80"),
        ])
    }

    @Test
    func postListAccountsRequest() throws {
        let endpoint = PostV1ListsAccounts(
            listID: .init(rawValue: "13585"),
            accountIDs: [.init(rawValue: "1"), .init(rawValue: "2")],
            authorization: authorization
        )

        #expect(endpoint.method == .post)
        #expect(endpoint.path == "/api/v1/lists/13585/accounts")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["account_ids"] as? [String] == ["1", "2"])
        case .multipart:
            #expect(Bool(false))
        }

        _ = try endpoint.decode(Data("{}".utf8))
    }

    @Test
    func deleteListAccountsRequest() throws {
        let endpoint = DeleteV1ListsAccounts(
            listID: .init(rawValue: "13585"),
            accountIDs: [.init(rawValue: "1"), .init(rawValue: "2")],
            authorization: authorization
        )

        #expect(endpoint.method == .delete)
        #expect(endpoint.path == "/api/v1/lists/13585/accounts")

        let body = try #require(endpoint.body)
        switch body {
        case .json(let jsonBody):
            let dictionary = try #require(JSONSerialization.jsonObject(with: jsonBody) as? [String: Any])
            #expect(dictionary["account_ids"] as? [String] == ["1", "2"])
        case .multipart:
            #expect(Bool(false))
        }

        _ = try endpoint.decode(Data("{}".utf8))
    }

    @Test
    func getAccountListsRequest() {
        let endpoint = GetV1AccountsLists(
            id: .init(rawValue: "42"),
            authorization: authorization
        )

        #expect(endpoint.method == .get)
        #expect(endpoint.path == "/api/v1/accounts/42/lists")
    }
}

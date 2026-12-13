import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/accounts/#create
public struct PostV1Accounts: HTTPEndpointRequest, Sendable {
    public typealias Response = OAuthToken
    public typealias AuthorizationType = Authorization?

    public init(
        host: String,
        appAccessToken: String,
        username: String,
        email: String,
        password: String,
        agreement: Bool,
        locale: String,
        reason: String? = nil
    ) {
        self.host = host
        self.authorization = Authorization(
            host: host,
            accountID: .init(rawValue: ""),
            oauthToken: appAccessToken
        )
        self.username = username
        self.email = email
        self.password = password
        self.agreement = agreement
        self.locale = locale
        self.reason = reason
    }

    public let host: String
    public var authorization: Authorization?
    public let username: String
    public let email: String
    public let password: String
    public let agreement: Bool
    public let locale: String
    public let reason: String?
    public var authority: String { host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/accounts" }
    public var body: EndpointRequestBody? {
        var jsonObject: [String: Any] = [
            "username": username,
            "email": email,
            "password": password,
            "agreement": agreement,
            "locale": locale,
        ]
        if let reason {
            jsonObject["reason"] = reason
        }
        return .jsonObject(jsonObject)
    }

    public func decode(_ data: Data) throws -> OAuthToken {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode(OAuthToken.self, from: data)
    }
}

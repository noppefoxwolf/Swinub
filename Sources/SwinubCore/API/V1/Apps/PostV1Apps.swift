import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/apps/
public struct PostV1Apps: HTTPEndpointRequest, Sendable {
    public typealias Response = MastodonApplication

    public init(
        host: String,
        clientName: String,
        redirectURI: String,
        website: String? = nil,
        scopes: [OAuthScope] = [.read]
    ) {
        self.host = host
        self.clientName = clientName
        self.redirectURI = redirectURI
        self.website = website
        self.scopes = scopes
    }
    public let host: String
    let clientName: String
    let redirectURI: String
    let website: String?
    let scopes: [OAuthScope]
    public var path: String { "/api/v1/apps" }
    public let method: HTTPRequest.Method = .post
    public var body: EndpointRequestBody? {
        var jsonObject: [String: Any] = [
            "client_name": clientName,
            "redirect_uris": redirectURI,
            "scopes": scopes.map(\.rawValue).joined(separator: " "),
        ]
        if let website {
            jsonObject["website"] = website
        }
        return .jsonObject(jsonObject)
    }
}

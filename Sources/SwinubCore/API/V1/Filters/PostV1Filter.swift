import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#create-v1
public struct PostV1Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterV1

    public init(
        authorization: Authorization,
        phrase: String,
        context: [FilterContextV1],
        irreversible: Bool,
        wholeWord: Bool,
        expiresIn: Int?
    ) {
        self.authorization = authorization
        self.phrase = phrase
        self.context = context
        self.irreversible = irreversible
        self.wholeWord = wholeWord
        self.expiresIn = expiresIn
    }
    public let authorization: Authorization
    let phrase: String
    let context: [FilterContextV1]
    let irreversible: Bool
    let wholeWord: Bool
    let expiresIn: Int?
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/filters" }
    public var body: EndpointRequestBody? {
        var jsonObject: [String: Any] = [
            "phrase": phrase,
            "context": context.map(\.rawValue),
            "irreversible": irreversible,
            "wholeWord": wholeWord,
        ]
        if let expiresIn {
            jsonObject["expires_in"] = String(expiresIn)
        }
        return .jsonObject(jsonObject)
    }
}

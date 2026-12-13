import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/filters/#update-v1
public struct PutV1Filter: HTTPEndpointRequest, Sendable {
    public typealias Response = FilterV1

    public init(
        authorization: Authorization,
        filterID: String,
        phrase: String,
        context: [FilterContextV1],
        irreversible: Bool = false,
        wholeWord: Bool = false,
        expiresIn: Int? = nil
    ) {
        self.authorization = authorization
        self.filterID = filterID
        self.phrase = phrase
        self.context = context
        self.irreversible = irreversible
        self.wholeWord = wholeWord
        self.expiresIn = expiresIn
    }
    public let authorization: Authorization
    let filterID: String
    let phrase: String
    let context: [FilterContextV1]
    let irreversible: Bool
    let wholeWord: Bool
    let expiresIn: Int?
    public var authority: String { authorization.host }
    public var path: String { "/api/v1/filters/\(filterID)" }
    public let method: HTTPRequest.Method = .put
    public var body: EndpointRequestBody? {
        var jsonObject: [String: Any] = [
            "phrase": phrase,
            "context": context.map(\.rawValue).joined(separator: ","),
            "irreversible": "\(irreversible)",
            "wholeWord": "\(wholeWord)",
        ]
        if let expiresIn {
            jsonObject["expires_in"] = String(expiresIn)
        }
        return .jsonObject(jsonObject)
    }
}

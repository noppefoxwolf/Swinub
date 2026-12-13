import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/media/#update
public struct PutV1Media: HTTPEndpointRequest, Sendable {
    public typealias Response = MediaAttachment

    public init(
        id: MediaAttachment.ID,
        description: String? = nil,
        focusX: Double? = nil,
        focusY: Double? = nil,
        authorization: Authorization
    ) {
        self.id = id
        self.description = description
        self.focusX = focusX
        self.focusY = focusY
        self.authorization = authorization
    }

    public let id: MediaAttachment.ID
    public let description: String?
    public let focusX: Double?
    public let focusY: Double?
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String { "/api/v1/media/\(id.rawValue)" }
    public var body: EndpointRequestBody? {
        var json: [String: Any] = [:]
        if let description {
            json["description"] = description
        }
        if let focusX, let focusY {
            json["focus"] = "\(focusX),\(focusY)"
        }
        return .jsonObject(json)
    }
}

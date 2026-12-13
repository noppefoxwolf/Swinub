import Foundation
import HTTPTypes

/// - SeeAlso: https://docs.joinmastodon.org/methods/media/#get
public struct GetV1Media: HTTPEndpointRequest, Sendable {
    public typealias Response = MediaAttachment

    public init(id: MediaAttachment.ID, authorization: Authorization) {
        self.authorization = authorization
        self.mediaAttachmentID = id
    }

    public let authorization: Authorization
    let mediaAttachmentID: MediaAttachment.ID
    public var host: String { authorization.host }
    public let method: HTTPRequest.Method = .get
    public var path: String { "/api/v1/media/\(mediaAttachmentID.rawValue)" }
}

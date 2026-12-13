import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/announcements/#dismiss
public struct PostV1AnnouncementsDismiss: HTTPEndpointRequest, Sendable {
    public typealias Response = PostV1AnnouncementsDismissResponse

    public init(id: Announcement.ID, authorization: Authorization) {
        self.id = id
        self.authorization = authorization
    }

    public let id: Announcement.ID
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .post
    public var path: String { "/api/v1/announcements/\(id)/dismiss" }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/announcements/#dismiss
public struct PostV1AnnouncementsDismissResponse: Codable, Sendable {}

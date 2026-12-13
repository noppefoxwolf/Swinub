import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/announcements/#delete-reactions
public struct DeleteV1AnnouncementsReactions: HTTPEndpointRequest, Sendable {
    public typealias Response = DeleteV1AnnouncementsReactionsResponse

    public init(id: Announcement.ID, name: String, authorization: Authorization) {
        self.id = id
        self.name = name
        self.authorization = authorization
    }

    public let id: Announcement.ID
    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .delete
    public var path: String {
        let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
        return "/api/v1/announcements/\(id)/reactions/\(encodedName)"
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/announcements/#delete-reactions
public struct DeleteV1AnnouncementsReactionsResponse: Codable, Sendable {}

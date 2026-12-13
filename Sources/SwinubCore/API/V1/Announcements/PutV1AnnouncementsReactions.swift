import Foundation
import HTTPTypes

// https://docs.joinmastodon.org/methods/announcements/#put-reactions
public struct PutV1AnnouncementsReactions: HTTPEndpointRequest, Sendable {
    public typealias Response = PutV1AnnouncementsReactionsResponse

    public init(id: Announcement.ID, name: String, authorization: Authorization) {
        self.id = id
        self.name = name
        self.authorization = authorization
    }

    public let id: Announcement.ID
    public let name: String
    public let authorization: Authorization
    public var authority: String { authorization.host }
    public let method: HTTPRequest.Method = .put
    public var path: String {
        let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
        return "/api/v1/announcements/\(id)/reactions/\(encodedName)"
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/announcements/#put-reactions
public struct PutV1AnnouncementsReactionsResponse: Codable, Sendable {}

import Foundation

// https://docs.joinmastodon.org/methods/instance/#activity
public struct InstanceActivity: Codable, Sendable {
    public let week: String
    public let statuses: String
    public let logins: String
    public let registrations: String
}

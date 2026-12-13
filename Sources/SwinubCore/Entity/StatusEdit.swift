import Foundation

// https://docs.joinmastodon.org/entities/StatusEdit/
public struct StatusEdit: Codable, Sendable {
    public let content: String
    public let spoilerText: String
    public let sensitive: Bool
    public let createdAt: Date
    public let account: Account
    public let poll: Poll?
    public let mediaAttachments: [MediaAttachment]
    public let emojis: [CustomEmoji]
    public let quote: Quote?

    public struct Poll: Codable, Sendable {
        public let options: [Option]
        public struct Option: Codable, Sendable {
            public let title: String
        }
    }
}

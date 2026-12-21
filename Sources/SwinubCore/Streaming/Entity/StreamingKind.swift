import Foundation

/// A streaming stream name. Compatible servers can return additional
/// values, so unknown stream names decode instead of failing the whole
/// message.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public struct StreamingKind: RawRepresentable, Codable, Equatable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let `public` = Self(rawValue: "public")
    public static let publicMedia = Self(rawValue: "public:media")
    public static let publicLocal = Self(rawValue: "public:local")
    public static let publicLocalMedia = Self(rawValue: "public:local:media")
    public static let publicRemote = Self(rawValue: "public:remote")
    public static let publicRemoteMedia = Self(rawValue: "public:remote:media")
    public static let hashtag = Self(rawValue: "hashtag")
    public static let hashtagLocal = Self(rawValue: "hashtag:local")
    public static let user = Self(rawValue: "user")
    public static let userNotification = Self(rawValue: "user:notification")
    public static let list = Self(rawValue: "list")
    public static let direct = Self(rawValue: "direct")
}

// https://docs.joinmastodon.org/methods/streaming/#events
public enum StreamingStreamQuery: Codable, Equatable, Hashable, Sendable {
    case `public`
    case publicMedia
    case publicLocal
    case publicLocalMedia
    case publicRemote
    case publicRemoteMedia
    case hashtag(tag: String)
    case hashtagLocal(tag: String)
    case user
    case userNotification
    case list(id: String)
    case direct

    var kind: StreamingKind {
        switch self {
        case .public: .public
        case .publicMedia: .publicMedia
        case .publicLocal: .publicLocal
        case .publicLocalMedia: .publicLocalMedia
        case .publicRemote: .publicRemote
        case .publicRemoteMedia: .publicRemoteMedia
        case .hashtag: .hashtag
        case .hashtagLocal: .hashtagLocal
        case .user: .user
        case .userNotification: .userNotification
        case .list: .list
        case .direct: .direct
        }
    }

    var queryItem: URLQueryItem? {
        switch self {
        case .hashtag(let tag), .hashtagLocal(let tag):
            URLQueryItem(name: "tag", value: tag)
        case .list(let id):
            URLQueryItem(name: "list", value: id)
        default:
            nil
        }
    }
}

import Foundation

/// A command sent over a multiplexed WebSocket streaming connection to
/// subscribe to or unsubscribe from a stream.
/// - SeeAlso: https://docs.joinmastodon.org/methods/streaming/
public enum StreamingCommand: Encodable, Equatable, Hashable, Sendable {
    case subscribe(StreamingStreamQuery)
    case unsubscribe(StreamingStreamQuery)

    private enum CodingKeys: String, CodingKey {
        case type
        case stream
        case tag
        case list
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let query: StreamingStreamQuery
        switch self {
        case .subscribe(let stream):
            try container.encode("subscribe", forKey: .type)
            query = stream
        case .unsubscribe(let stream):
            try container.encode("unsubscribe", forKey: .type)
            query = stream
        }

        try container.encode(query.kind.rawValue, forKey: .stream)
        switch query {
        case .hashtag(let tag), .hashtagLocal(let tag):
            try container.encode(tag, forKey: .tag)
        case .list(let id):
            try container.encode(id, forKey: .list)
        default:
            break
        }
    }
}

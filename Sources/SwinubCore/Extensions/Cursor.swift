import Foundation

/// Pagination cursor derived from the `Link` response header.
public struct PreviousCursor: Codable, Equatable, Sendable {
    public init(minID: String) {
        self.minID = minID
    }

    public let minID: String
}

/// Pagination cursor derived from the `Link` response header.
public struct NextCursor: Codable, Equatable, Sendable {
    public init(maxID: String) {
        self.maxID = maxID
    }

    public let maxID: String
}

/// Offset pagination cursor derived from the `Link` response header,
/// for endpoints that page by `offset` instead of `max_id`/`min_id`.
public struct OffsetCursor: Codable, Equatable, Sendable {
    public init(offset: Int) {
        self.offset = offset
    }

    public let offset: Int
}

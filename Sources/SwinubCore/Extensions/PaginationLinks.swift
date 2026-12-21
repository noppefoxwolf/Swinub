import Foundation

/// The `next`/`prev` links from a `Link` response header, with their full
/// query items preserved.
///
/// Cursor-based endpoints only need `max_id`/`min_id` (see
/// `ResponseHeaderLinkDecoder.decode(from:)` and `HTTPResponse.cursors`),
/// but offset-based endpoints (search, trends, directory, followed tags,
/// ...) page through other query parameters. Keeping the whole query lets
/// callers page either kind uniformly:
///
/// ```swift
/// let links = httpResponse.paginationLinks
/// let nextOffset = links.next?.offset
/// let nextQuery = links.next?.queryItems
/// ```
public struct PaginationLinks: Equatable, Sendable {
    /// One link from the `Link` header.
    public struct Link: Equatable, Sendable {
        /// A single query item of the link URL.
        public struct QueryItem: Equatable, Sendable {
            public let name: String
            public let value: String?

            public init(name: String, value: String?) {
                self.name = name
                self.value = value
            }
        }

        public let url: URL
        public let queryItems: [QueryItem]

        public init(url: URL, queryItems: [QueryItem]) {
            self.url = url
            self.queryItems = queryItems
        }

        public func queryValue(forName name: String) -> String? {
            queryItems.first(where: { $0.name == name })?.value
        }

        /// The `max_id` query value, if present.
        public var maxID: String? { queryValue(forName: "max_id") }

        /// The `min_id` query value, if present.
        public var minID: String? { queryValue(forName: "min_id") }

        /// The `offset` query value, if present and numeric.
        public var offset: Int? { queryValue(forName: "offset").flatMap(Int.init) }

        public var nextCursor: NextCursor? { maxID.map(NextCursor.init(maxID:)) }
        public var previousCursor: PreviousCursor? { minID.map(PreviousCursor.init(minID:)) }
        public var offsetCursor: OffsetCursor? { offset.map(OffsetCursor.init(offset:)) }
    }

    public let previous: Link?
    public let next: Link?

    public init(previous: Link?, next: Link?) {
        self.previous = previous
        self.next = next
    }
}

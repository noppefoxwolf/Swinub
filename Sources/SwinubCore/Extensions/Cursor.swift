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

/// Decodes pagination links and cursors from the `Link` response header.
public struct ResponseHeaderLinkDecoder {
    public init() {}

    /// Decodes the full `next`/`prev` links, preserving every query item.
    public func decodeLinks(from data: Data) -> PaginationLinks {
        guard let text = String(data: data, encoding: .utf8) else {
            return PaginationLinks(previous: nil, next: nil)
        }
        return decodeLinks(from: text)
    }

    /// Decodes the full `next`/`prev` links, preserving every query item.
    public func decodeLinks(from headerValue: String) -> PaginationLinks {
        var previous: PaginationLinks.Link?
        var next: PaginationLinks.Link?

        for entry in Self.splitEntries(headerValue) {
            guard let link = Self.parseEntry(entry) else { continue }
            for relation in link.relations {
                switch relation {
                case "next":
                    next = link.link
                case "prev":
                    previous = link.link
                default:
                    break
                }
            }
        }
        return PaginationLinks(previous: previous, next: next)
    }

    /// Decodes only the `max_id`/`min_id` cursors.
    ///
    /// Offset-based endpoints have no such cursors; use
    /// `decodeLinks(from:)` for those.
    public func decode(from data: Data) -> (previous: PreviousCursor?, next: NextCursor?) {
        let links = decodeLinks(from: data)
        return (
            previous: links.previous?.previousCursor,
            next: links.next?.nextCursor
        )
    }

    /// Splits a `Link` header into entries on commas that are outside
    /// `<...>` and quoted strings.
    private static func splitEntries(_ headerValue: String) -> [Substring] {
        var entries: [Substring] = []
        var start = headerValue.startIndex
        var inAngleBrackets = false
        var inQuotes = false
        var index = headerValue.startIndex
        while index < headerValue.endIndex {
            switch headerValue[index] {
            case "<" where !inQuotes:
                inAngleBrackets = true
            case ">" where !inQuotes:
                inAngleBrackets = false
            case "\"" where !inAngleBrackets:
                inQuotes.toggle()
            case "," where !inAngleBrackets && !inQuotes:
                entries.append(headerValue[start..<index])
                start = headerValue.index(after: index)
            default:
                break
            }
            index = headerValue.index(after: index)
        }
        entries.append(headerValue[start...])
        return entries
    }

    private static func parseEntry(
        _ entry: Substring
    ) -> (link: PaginationLinks.Link, relations: [String])? {
        guard let open = entry.firstIndex(of: "<"),
            let close = entry[open...].firstIndex(of: ">")
        else { return nil }
        let urlString = entry[entry.index(after: open)..<close]
        guard let url = URL(string: String(urlString)) else { return nil }

        var relations: [String] = []
        let parameters = entry[entry.index(after: close)...]
        for parameter in parameters.split(separator: ";") {
            let parts = parameter.split(separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let name = parts[0].trimmingCharacters(in: .whitespaces)
            var value = parts[1].trimmingCharacters(in: .whitespaces)
            if value.hasPrefix("\""), value.hasSuffix("\""), value.count >= 2 {
                value = String(value.dropFirst().dropLast())
            }
            if name == "rel" {
                relations = value.split(separator: " ").map(String.init)
            }
        }
        guard !relations.isEmpty else { return nil }

        let queryItems =
            URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .map { PaginationLinks.Link.QueryItem(name: $0.name, value: $0.value) } ?? []
        return (PaginationLinks.Link(url: url, queryItems: queryItems), relations)
    }
}

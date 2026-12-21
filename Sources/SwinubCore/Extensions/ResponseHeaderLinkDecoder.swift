import Foundation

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

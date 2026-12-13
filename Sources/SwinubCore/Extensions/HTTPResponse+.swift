import HTTPTypes
import Foundation

extension HTTPResponse {
    /// The `max_id`/`min_id` pagination cursors from the `Link` header.
    public var cursors: (previous: PreviousCursor?, next: NextCursor?) {
        guard let linkFieldValue = headerFields[.link] else { return (nil, nil) }
        let decoder = ResponseHeaderLinkDecoder()
        return decoder.decode(from: Data(linkFieldValue.utf8))
    }

    /// The full `next`/`prev` pagination links from the `Link` header,
    /// including offset-based paging and every other query item.
    public var paginationLinks: PaginationLinks {
        guard let linkFieldValue = headerFields[.link] else {
            return PaginationLinks(previous: nil, next: nil)
        }
        return ResponseHeaderLinkDecoder().decodeLinks(from: linkFieldValue)
    }
}

import Foundation

extension KeyedDecodingContainer {
    /// Decodes an optional URL, returning `nil` instead of throwing when the
    /// value is missing, null, or not a valid URL.
    ///
    /// Entities call this explicitly for URL fields that compatible servers
    /// sometimes fill with unusable values. It is internal so that importing
    /// SwinubCore does not change `decodeIfPresent` behavior in client code.
    func decodeLenientURLIfPresent(forKey key: Key) throws -> URL? {
        try? decodeIfPresent(URL.self, forKey: key)
    }

    /// Decodes optional emoji reactions, returning `nil` instead of throwing
    /// when the value has an incompatible shape.
    ///
    /// Some servers reuse the same key with a different structure; entities
    /// call this explicitly for that field.
    func decodeLenientEmojiReactionsIfPresent(forKey key: Key) throws -> [EmojiReaction]? {
        try? decodeIfPresent([EmojiReaction].self, forKey: key)
    }

    // Decodes both ["value"] and "value".
    func decodeArrayOrValue<T: Decodable>(_ type: T.Type, forKey key: Key) throws -> [T] {
        do {
            return try decode([T].self, forKey: key)
        } catch let error as DecodingError {
            if case .typeMismatch = error {
                let value = try decode(T.self, forKey: key)
                return [value]
            } else {
                throw error
            }
        }
    }
}

/// A type-safe identifier for a Mastodon entity.
///
/// Each entity defines its own `ID` type conforming to this protocol, so
/// identifiers for different entities stay distinct at compile time while
/// sharing one implementation: a single string raw value, encoded as a
/// bare JSON string. Decoding also accepts a JSON number, because some
/// compatible servers return numeric IDs.
public protocol MastodonID:
    RawRepresentable, Codable, Equatable, Hashable, Sendable, CustomStringConvertible
where RawValue == String {
    init(rawValue: String)
}

extension MastodonID {
    public var description: String { rawValue }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let stringValue = try? container.decode(String.self) {
            self.init(rawValue: stringValue)
        } else {
            let intValue = try container.decode(Int64.self)
            self.init(rawValue: String(intValue))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// Property wrapper that boxes a value, allowing recursive value types.
@propertyWrapper
public enum Boxed<T: Sendable>: Sendable {
    indirect case wrapped(T)

    public init(wrappedValue initialValue: T) {
        self = .wrapped(initialValue)
    }

    public var wrappedValue: T {
        get {
            switch self {
            case .wrapped(let x): return x
            }
        }
        set { self = .wrapped(newValue) }
    }
}

extension Boxed: Decodable where T: Decodable {
    public init(from decoder: any Decoder) throws {
        try self.init(wrappedValue: T(from: decoder))
    }
}

extension Boxed: Encodable where T: Encodable {
    public func encode(to encoder: any Encoder) throws {
        try wrappedValue.encode(to: encoder)
    }
}

extension KeyedDecodingContainer {
    func decode<T: Decodable>(_: Boxed<T>.Type, forKey key: Key) throws -> Boxed<T> {
        return try Boxed(wrappedValue: decode(T.self, forKey: key))
    }

    func decode<T: Decodable>(_: Boxed<T?>.Type, forKey key: Key) throws -> Boxed<T?> {
        return try Boxed(wrappedValue: decodeIfPresent(T.self, forKey: key))
    }
}

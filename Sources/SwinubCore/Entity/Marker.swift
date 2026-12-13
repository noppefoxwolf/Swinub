import Foundation

// https://docs.joinmastodon.org/entities/Marker/
public struct Marker: Codable, Sendable {
    public let lastReadID: String
    public let version: Int
    public let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case lastReadID = "lastReadId"
        case version, updatedAt
    }
}

/// - SeeAlso: https://docs.joinmastodon.org/methods/markers/
public struct MarkerTimeline: Codable, Hashable, Sendable, Equatable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.rawValue = try container.decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }

    public static var home: Self { Self.init(rawValue: "home") }
    public static var notifications: Self { Self.init(rawValue: "notifications") }
}

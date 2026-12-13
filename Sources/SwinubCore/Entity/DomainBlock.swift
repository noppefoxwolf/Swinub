import Foundation

// https://docs.joinmastodon.org/entities/DomainBlock/
public struct DomainBlock: Codable, Sendable {
    public let domain: String
    public let digest: String
    public let severity: Severity
    public let comment: String?

    public struct Severity: RawRepresentable, Codable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static let silence = Self(rawValue: "silence")
        public static let suspend = Self(rawValue: "suspend")
        public static let noop = Self(rawValue: "noop")
    }
}

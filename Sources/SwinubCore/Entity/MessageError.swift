import Foundation

/// An error carrying only a human-readable message.
public struct MessageError: LocalizedError, Sendable {
    public var errorDescription: String?

    public init(errorDescription: String?) {
        self.errorDescription = errorDescription
    }
}

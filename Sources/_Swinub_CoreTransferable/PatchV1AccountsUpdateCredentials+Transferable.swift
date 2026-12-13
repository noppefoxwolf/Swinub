#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore

extension PatchV1AccountsUpdateCredentials {
    /// Sets the avatar from a `Transferable` value.
    public mutating func setAvatar(_ value: (any Transferable & Sendable)?) async throws {
        if let value {
            avatar = try await MultipartFormItem.Part(value)
        } else {
            avatar = nil
        }
    }

    /// Sets the header from a `Transferable` value.
    public mutating func setHeader(_ value: (any Transferable & Sendable)?) async throws {
        if let value {
            header = try await MultipartFormItem.Part(value)
        } else {
            header = nil
        }
    }
}
#endif

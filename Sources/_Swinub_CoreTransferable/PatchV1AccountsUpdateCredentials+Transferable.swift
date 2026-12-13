#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore

extension PatchV1AccountsUpdateCredentials {
    /// Sets the avatar from a `Transferable` value.
    public mutating func setAvatar(_ value: (any Transferable & Sendable)?) async throws {
        avatar = try await value.map { try await MultipartFormItem.Part($0) }
    }

    /// Sets the header from a `Transferable` value.
    public mutating func setHeader(_ value: (any Transferable & Sendable)?) async throws {
        header = try await value.map { try await MultipartFormItem.Part($0) }
    }
}
#endif

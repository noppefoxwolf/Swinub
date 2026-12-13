#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore

extension PostV2Media {
    /// Creates a request from a `Transferable` media value.
    public init(
        media: any Transferable & Sendable,
        authorization: Authorization
    ) async throws {
        self.init(
            authorization: authorization,
            file: try await MultipartFormItem.Part(media)
        )
    }
}
#endif

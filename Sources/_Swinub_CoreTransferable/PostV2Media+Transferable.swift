#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore

extension PostV2Media {
    /// Creates a request from a `Transferable` media value.
    public init(
        media: any Transferable & Sendable,
        authorization: Authorization
    ) {
        self.init(
            file: MultipartFormItem.Part(media),
            authorization: authorization
        )
    }
}
#endif

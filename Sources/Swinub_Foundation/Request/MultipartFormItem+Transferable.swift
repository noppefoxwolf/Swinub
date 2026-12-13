#if canImport(CoreTransferable)
import CoreTransferable
import CoreTransferableBackport
import Foundation
import Swinub_Core

extension MultipartFormItem {
    public init(name: String, value: (any Transferable & Sendable)?) {
        self.init(name: name) {
            guard let value else { return nil }
            let contentType = value.compatible.exportedContentTypes().first
            let data = try await value.compatible.exported(
                as: contentType ?? .utf8PlainText
            )
            return Part(
                data: data,
                filename: value.compatible.suggestedFilename,
                contentType: contentType?.identifier
            )
        }
    }
}
#endif

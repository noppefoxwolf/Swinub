#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore
import UniformTypeIdentifiers

extension MultipartFormItem.Part {
    /// Creates a part from a `Transferable` value. The value is exported
    /// lazily, when the request body is assembled.
    public init(_ value: any Transferable & Sendable) {
        self.init(load: {
            let contentType = value.exportedContentTypes().first
            let data = try await value.exported(
                as: contentType ?? .utf8PlainText
            )
            return MultipartFormItem.Part(
                data: data,
                filename: value.suggestedFilename,
                contentType: contentType?.identifier
            )
        })
    }
}

extension MultipartFormItem {
    public init(name: String, value: (any Transferable & Sendable)?) {
        self.init(name: name, part: value.map { MultipartFormItem.Part($0) })
    }
}
#endif

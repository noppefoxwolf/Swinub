#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore
import UniformTypeIdentifiers

extension MultipartFormItem.Part {
    /// Creates a part from a `Transferable` value by exporting it as data.
    public init(_ value: any Transferable & Sendable) async throws {
        let contentType = value.exportedContentTypes().first
        let data = try await value.exported(
            as: contentType ?? .utf8PlainText
        )
        self.init(
            data: data,
            filename: value.suggestedFilename,
            contentType: contentType?.identifier
        )
    }
}

extension MultipartFormItem {
    public init(name: String, value: (any Transferable & Sendable)?) {
        self.init(name: name) {
            guard let value else { return nil }
            return try await Part(value)
        }
    }
}
#endif

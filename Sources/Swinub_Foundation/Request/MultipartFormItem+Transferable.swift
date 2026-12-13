#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import SwinubCore

extension MultipartFormItem {
    public init(name: String, value: (any Transferable & Sendable)?) {
        self.init(name: name) {
            guard let value else { return nil }
            return try await Self.part(for: value)
        }
    }

    private static func part<T: Transferable & Sendable>(for value: T) async throws -> Part {
        let contentType = value.exportedContentTypes().first
        let data = try await value.exported(
            as: contentType ?? .utf8PlainText
        )
        return Part(
            data: data,
            filename: value.suggestedFilename,
            contentType: contentType?.identifier
        )
    }
}
#endif

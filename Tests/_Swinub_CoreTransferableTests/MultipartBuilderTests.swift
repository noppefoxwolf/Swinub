#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import Testing

@testable import SwinubCore
@testable import _Swinub_CoreTransferable

@Suite
struct MultipartBuilderTests {
    @Test
    func stringExport() async throws {
        let value1 = "text"
        #expect(value1.exportedContentTypes() == [.utf8PlainText])
        #expect(value1.suggestedFilename == nil)
        try await #expect(value1.exported(as: .utf8PlainText) == Data("text".utf8))
    }

    @Test
    func extract() async throws {
        let jpeg = Jpeg(data: Data("test".utf8), name: "test.jpg")
        let filename = jpeg.suggestedFilename
        let contentType = jpeg.exportedContentTypes().first
        let data = try await jpeg.exported(as: contentType ?? .utf8PlainText)
        #expect(filename == "file.jpg")
        #expect(contentType == .jpeg)
        #expect(data.count == 4)
    }
}

struct Jpeg: Transferable, Sendable {
    let data: Data
    let name: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { $0.data }
            .suggestedFileName("file.jpg")
    }
}

#endif

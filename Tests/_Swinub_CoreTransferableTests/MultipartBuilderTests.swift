#if canImport(CoreTransferable)
import CoreTransferable
import Foundation
import Testing
import UniformTypeIdentifiers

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

    @Test
    func postV2MediaFromTransferable() async throws {
        let authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "token"
        )
        let request = PostV2Media(
            media: Jpeg(data: Data("test".utf8), name: "test.jpg"),
            authorization: authorization
        )
        guard case .multipart(let items) = request.body else {
            Issue.record("expected multipart body")
            return
        }
        let data = try await MultipartBuilder().build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains("test"))
        #expect(body.contains("filename=\"file.jpg\""))
        #expect(body.contains(UTType.jpeg.identifier))
    }

    @Test
    func avatarAndHeaderFromTransferable() async throws {
        let authorization = Authorization(
            host: "example.com",
            accountID: .init(rawValue: "1"),
            accessToken: "token"
        )
        var request = PatchV1AccountsUpdateCredentials(authorization: authorization)
        request.avatar = MultipartFormItem.Part(Jpeg(data: Data("avatar".utf8), name: "avatar.jpg"))
        request.header = MultipartFormItem.Part(Jpeg(data: Data("header".utf8), name: "header.jpg"))
        guard case .multipart(let items) = request.body else {
            Issue.record("expected multipart body")
            return
        }
        let data = try await MultipartBuilder().build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains("avatar"))
        #expect(body.contains("header"))

        request.avatar = nil
        request.header = nil
        #expect(request.avatar == nil)
        #expect(request.header == nil)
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

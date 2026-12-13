import Foundation
import Testing

@testable import SwinubCore

@Suite
struct MultipartTests {
    @Test
    func postV2MediaBodyUsesPart() async throws {
        let authorization = Authorization(host: "example.com", accountID: .init(rawValue: "1"), accessToken: "token")
        var request = PostV2Media(
            file: .init(
                data: Data("jpeg".utf8),
                filename: "file.jpg",
                contentType: "public.jpeg"
            ),
            authorization: authorization
        )
        request.description = "alt text"

        guard case .multipart(let items) = request.body else {
            Issue.record("expected multipart body")
            return
        }
        #expect(items.map(\.name) == ["file", "description"])

        let data = try await MultipartBuilder().build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains("filename=\"file.jpg\""))
        #expect(body.contains("public.jpeg"))
        #expect(body.contains("alt text"))
    }

    @Test
    func updateCredentialsBodyUsesParts() async throws {
        let authorization = Authorization(host: "example.com", accountID: .init(rawValue: "1"), accessToken: "token")
        var request = PatchV1AccountsUpdateCredentials(authorization: authorization)
        request.avatar = .init(
            data: Data("png".utf8),
            filename: "avatar.png",
            contentType: "public.png"
        )

        guard case .multipart(let items) = request.body else {
            Issue.record("expected multipart body")
            return
        }
        let data = try await MultipartBuilder().build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains("name=\"avatar\""))
        #expect(body.contains("filename=\"avatar.png\""))
        #expect(!body.contains("name=\"header\""))
    }

    @Test
    func boundaryIsUniquePerBuilder() {
        #expect(MultipartBuilder().boundary != MultipartBuilder().boundary)
        #expect(!MultipartBuilder().boundary.contains("__boundary__"))
    }

    @Test
    func stringPartContentTypeIsMIMEType() async throws {
        let items = [MultipartFormItem(name: "description", value: "alt text")]
        let data = try await MultipartBuilder(boundary: "test-boundary").build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains("Content-Type: text/plain; charset=utf-8"))
        #expect(!body.contains("public.utf8-plain-text"))
    }

    @Test
    func filenameIsSanitized() async throws {
        let items = [
            MultipartFormItem(
                name: "file",
                value: Data("jpeg".utf8),
                filename: "evil\"\r\nContent-Type: text/html",
                contentType: "image/jpeg"
            )
        ]
        let data = try await MultipartBuilder(boundary: "test-boundary").build(items)
        let body = String(decoding: data, as: UTF8.self)
        #expect(body.contains(#"filename="evilContent-Type: text/html""#))
        #expect(!body.contains("\r\nContent-Type: text/html\r\n\r\n"))
    }

    @Test
    func partLoadIsDeferredUntilBuild() async throws {
        let authorization = Authorization(host: "example.com", accountID: .init(rawValue: "1"), accessToken: "token")
        let counter = LoadCounter()
        let request = PostV2Media(
            file: MultipartFormItem.Part(load: {
                await counter.increment()
                return MultipartFormItem.Part(data: Data("jpeg".utf8), filename: "file.jpg")
            }),
            authorization: authorization
        )
        guard case .multipart(let items) = request.body else {
            Issue.record("expected multipart body")
            return
        }
        #expect(await counter.count == 0)

        let data = try await MultipartBuilder().build(items)
        #expect(await counter.count == 1)
        #expect(String(decoding: data, as: UTF8.self).contains("jpeg"))
    }
}

actor LoadCounter {
    private(set) var count = 0
    func increment() { count += 1 }
}

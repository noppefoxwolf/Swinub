import Foundation

struct MultipartBuilder {
    let boundary: String

    init(boundary: String = "SwinubBoundary-\(UUID().uuidString)") {
        self.boundary = boundary
    }

    func build(_ items: [MultipartFormItem]) async throws -> Data {
        var data = Data()

        for item in items {
            if let part = try await item.load() {
                let content = try await part.loadContent()
                data.append(
                    Data.multipart(
                        boundary: boundary,
                        key: item.name,
                        filename: content.filename,
                        contentType: content.contentType,
                        value: content.data
                    )
                )
            }
        }

        data.append(Data.multipartEnd(boundary: boundary))
        return data
    }

    var contentType: String {
        #"multipart/form-data; charset=utf-8; boundary="\#(boundary)""#
    }
}

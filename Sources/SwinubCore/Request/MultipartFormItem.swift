import Foundation

/// A part of a `multipart/form-data` request body.
public struct MultipartFormItem: Sendable {
    public struct Part: Sendable {
        public let data: Data
        public let filename: String?
        public let contentType: String?

        public init(data: Data, filename: String? = nil, contentType: String? = nil) {
            self.data = data
            self.filename = filename
            self.contentType = contentType
        }
    }

    public let name: String
    let load: @Sendable () async throws -> Part?

    public init(name: String, load: @escaping @Sendable () async throws -> Part?) {
        self.name = name
        self.load = load
    }

    public init(name: String, part: Part?) {
        self.init(name: name) { part }
    }

    public init(name: String, value: String?) {
        self.init(name: name) {
            value.map {
                Part(data: Data($0.utf8), contentType: "text/plain; charset=utf-8")
            }
        }
    }

    public init(
        name: String,
        value: Data?,
        filename: String? = nil,
        contentType: String? = nil
    ) {
        self.init(name: name) {
            value.map { Part(data: $0, filename: filename, contentType: contentType) }
        }
    }
}

import Foundation

/// A part of a `multipart/form-data` request body.
public struct MultipartFormItem: Sendable {
    /// A file part whose contents are loaded lazily, when the request
    /// body is assembled.
    public struct Part: Sendable {
        struct Content: Sendable {
            let data: Data
            let filename: String?
            let contentType: String?
        }

        let loadContent: @Sendable () async throws -> Content

        public init(data: Data, filename: String? = nil, contentType: String? = nil) {
            loadContent = {
                Content(data: data, filename: filename, contentType: contentType)
            }
        }

        /// Creates a part that is loaded on demand, when the request body
        /// is assembled, instead of at initialization time.
        public init(load: @escaping @Sendable () async throws -> Part) {
            loadContent = { try await load().loadContent() }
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

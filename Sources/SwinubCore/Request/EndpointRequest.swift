import Foundation
import HTTPTypes

public protocol EndpointRequest: Sendable {
    associatedtype Response: Decodable & Sendable
    associatedtype AuthorizationValue: Sendable

    /// https
    var scheme: String { get }

    /// Instance host, for example `example.com`.
    var host: String { get }

    /// /users/1
    var path: String { get }

    /// https://example.com/users/1
    var url: URL { get throws }

    var authorization: AuthorizationValue { get }

    var queryItems: [URLQueryItem] { get }

    var body: EndpointRequestBody? { get }

    func decode(_ data: Data) throws -> Response
}

public enum EndpointRequestBody: Sendable {
    /// A JSON-encoded request body.
    ///
    /// Encode parameters at the endpoint, for example with `JSONEncoder`
    /// and an `Encodable` parameters type, and pass the resulting `Data`.
    case json(Data)
    case multipart([MultipartFormItem])
}

extension EndpointRequestBody {
    /// Builds a JSON body from a dictionary of JSON-safe values
    /// (`String`, `Int`, `Bool`, arrays, and dictionaries of those).
    ///
    /// The dictionary is serialized eagerly so that no untyped value is
    /// stored in the body. A serialization failure here is a programmer
    /// error in the endpoint definition, not a runtime condition, because
    /// endpoints only pass values they constructed themselves.
    static func jsonObject(_ object: [String: Any]) -> EndpointRequestBody {
        do {
            return .json(try JSONSerialization.data(withJSONObject: object, options: []))
        } catch {
            preconditionFailure("Endpoint JSON body is not serializable: \(error)")
        }
    }
}

import Foundation

extension Data {
    static func multipart(
        boundary: String,
        key: String,
        filename: String?,
        contentType: String?,
        value: Data
    ) -> Data {
        var data = Data()
        data.append(Data("\r\n--\(boundary)\r\n".utf8))
        data.append(
            Data("Content-Disposition: form-data; name=\"\(sanitized(key))\"".utf8)
        )
        if let filename {
            data.append(Data("; filename=\"\(sanitized(filename))\"\r\n".utf8))
        } else {
            data.append(Data("\r\n".utf8))
        }
        if let contentType {
            data.append(Data("Content-Type: \(contentType)\r\n".utf8))
        }
        data.append(Data("\r\n".utf8))
        data.append(value)
        return data
    }

    /// Strips characters that would break out of the quoted
    /// Content-Disposition parameter value.
    private static func sanitized(_ value: String) -> String {
        // Filter by scalar, not Character: "\r\n" is a single grapheme
        // cluster and would slip past Character comparisons.
        String(
            String.UnicodeScalarView(
                value.unicodeScalars.filter {
                    $0 != "\"" && $0 != "\r" && $0 != "\n" && $0 != "\0"
                }
            )
        )
    }

    static func multipartEnd(boundary: String) -> Data {
        Data("\r\n--\(boundary)--\r\n".utf8)
    }
}

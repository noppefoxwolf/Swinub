import Foundation
import HTTPTypes

/// Errors thrown by Swinub itself.
public struct SwinubError: LocalizedError, Sendable {
    public let error: any Error
    public let httpResponse: HTTPResponse

    public init(error: any Error, httpResponse: HTTPResponse) {
        self.error = error
        self.httpResponse = httpResponse
    }

    public var errorDescription: String? {
        switch error {
        case let mastodonError as MastodonError:
            let text = mastodonError.description ?? mastodonError.error
            let messages = text.split(separator: ":")
            if messages.count > 1 {
                return messages.dropFirst().joined(separator: ":")
            } else {
                return text
            }
        case let messageError as MessageError:
            return messageError.errorDescription
        default:
            return error.localizedDescription
        }
    }
}

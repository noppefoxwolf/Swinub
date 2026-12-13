import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

extension URLSessionWebSocketTask.Message {
    func string() -> String? {
        guard case .string(let string) = self else { return nil }
        return string
    }
}

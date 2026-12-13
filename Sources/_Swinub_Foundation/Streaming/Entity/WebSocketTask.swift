import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

/// A WebSocket connection task that decodes streaming messages.
public final class WebSocketTask<Message: Decodable & Sendable>: Sendable {
    public let task: URLSessionWebSocketTask
    public let messages: AsyncThrowingStream<Message, any Error>

    init<RequestType: EndpointRequest>(_ task: URLSessionWebSocketTask, request: RequestType)
    where RequestType.Response == Message {
        self.task = task
        self.messages = AsyncThrowingStream<Message, any Error>(
            unfolding: {
                try await nextStreamingMessage(request: request) {
                    try await task.receive().string()
                }
            }
        )
    }

    public func resume() {
        task.resume()
    }

    public func cancel() {
        task.cancel(with: .normalClosure, reason: nil)
    }
}

/// Receives messages until one decodes successfully.
///
/// Binary messages and messages that fail to decode (unknown events,
/// payloads from compatible servers with a different shape) are skipped so
/// that one bad message does not end the stream. The stream only ends when
/// receiving fails — the connection closes or errors — or when the
/// consuming task is cancelled; those errors are thrown to the consumer.
func nextStreamingMessage<RequestType: EndpointRequest>(
    request: RequestType,
    receive: @Sendable () async throws -> String?
) async throws -> RequestType.Response {
    while true {
        try Task.checkCancellation()
        guard let string = try await receive() else {
            continue
        }
        if let message = try? request.decode(Data(string.utf8)) {
            return message
        }
    }
}

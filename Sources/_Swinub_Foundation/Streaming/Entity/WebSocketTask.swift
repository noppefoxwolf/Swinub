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
                try await withTaskCancellationHandler {
                    try await nextStreamingMessage(request: request) {
                        try await task.receive().string()
                    }
                } onCancel: {
                    task.cancel(with: .normalClosure, reason: nil)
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

    /// Sends a multiplexing command (`subscribe` or `unsubscribe`) over this
    /// WebSocket connection.
    public func send(_ command: StreamingCommand) async throws {
        let data = try JSONEncoder().encode(command)
        guard let text = String(data: data, encoding: .utf8) else {
            throw MessageError(errorDescription: "Failed to encode streaming command as UTF-8")
        }
        try await task.send(.string(text))
    }

    /// Sends a WebSocket ping frame and waits for the matching pong.
    public func ping() async throws {
        try await sendWebSocketPing { pongReceiveHandler in
            task.sendPing { error in
                pongReceiveHandler(error)
            }
        }
    }
}

/// Internal transport boundary so `StreamingConnection` can be tested
/// deterministically without opening real network sockets.
protocol StreamingSocket: Sendable {
    var messages: AsyncThrowingStream<StreamingMessage, any Error> { get }
    func resume()
    func cancel()
    func send(_ command: StreamingCommand) async throws
    func ping() async throws
}

extension WebSocketTask: StreamingSocket where Message == StreamingMessage {}

/// Bridges a callback-based WebSocket ping into `async throws`, ensuring the
/// continuation is resumed at most once even if `sendPing` invokes its handler
/// multiple times or the surrounding task is cancelled.
func sendWebSocketPing(
    _ send: @Sendable (@escaping @Sendable ((any Error)?) -> Void) -> Void
) async throws {
    let state = PingContinuationState()
    try await withTaskCancellationHandler {
        try await withCheckedThrowingContinuation { continuation in
            guard state.begin(continuation: continuation) else {
                continuation.resume(throwing: CancellationError())
                return
            }
            send { error in
                if let error {
                    state.finish(throwing: error)
                } else {
                    state.finish()
                }
            }
        }
    } onCancel: {
        state.finish(throwing: CancellationError())
    }
}

private final class PingContinuationState: @unchecked Sendable {
    private enum Phase {
        case pending
        case waiting(CheckedContinuation<Void, any Error>)
        case finished
    }

    private let lock = NSLock()
    private var phase: Phase = .pending

    func begin(continuation: CheckedContinuation<Void, any Error>) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        switch phase {
        case .pending:
            phase = .waiting(continuation)
            return true
        case .waiting, .finished:
            return false
        }
    }

    func finish() {
        resume { $0.resume() }
    }

    func finish(throwing error: any Error) {
        resume { $0.resume(throwing: error) }
    }

    private func resume(_ body: (CheckedContinuation<Void, any Error>) -> Void) {
        lock.lock()
        let continuation: CheckedContinuation<Void, any Error>?
        switch phase {
        case .waiting(let cont):
            phase = .finished
            continuation = cont
        case .pending:
            phase = .finished
            continuation = nil
        case .finished:
            continuation = nil
        }
        lock.unlock()

        if let continuation {
            body(continuation)
        }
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

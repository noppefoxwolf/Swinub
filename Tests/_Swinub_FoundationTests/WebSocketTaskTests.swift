import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing

@testable import _Swinub_Foundation

@Suite
struct WebSocketTaskTests {
    @Test func pingSucceedsOnNilError() async throws {
        try await sendWebSocketPing { completion in
            completion(nil)
        }
    }

    @Test func pingThrowsOnError() async {
        await #expect(throws: URLError.self) {
            try await sendWebSocketPing { completion in
                completion(URLError(.networkConnectionLost))
            }
        }
    }

    @Test func pingIgnoresDuplicateErrorCallbacks() async {
        await #expect(throws: URLError.self) {
            try await sendWebSocketPing { completion in
                completion(URLError(.networkConnectionLost))
                completion(URLError(.cancelled))
            }
        }
    }

    @Test func pingIgnoresSubsequentCallbackAfterSuccess() async throws {
        try await sendWebSocketPing { completion in
            completion(nil)
            completion(URLError(.cancelled))
        }
    }

    @Test func pingResumesWithCancellationErrorWhenTaskCancelled() async {
        let handlerBox = HandlerBox()

        let task = Task {
            try await sendWebSocketPing { completion in
                handlerBox.store(completion)
            }
        }

        // Wait until the handler is captured, then cancel the task.
        while !handlerBox.hasHandler {
            await Task.yield()
        }
        task.cancel()

        await #expect(throws: CancellationError.self) {
            try await task.value
        }

        // Late or duplicate callbacks after cancellation must not crash.
        handlerBox.invoke(with: URLError(.cancelled))
        handlerBox.invoke(with: nil)
    }

    @Test func pingThrowsCancellationErrorWhenAlreadyCancelled() async {
        let called = Flag()
        let (stream, continuation) = AsyncStream<Void>.makeStream()

        let task = Task {
            for await _ in stream {}
            try await sendWebSocketPing { completion in
                called.set()
                completion(nil)
            }
        }
        task.cancel()
        continuation.finish()

        await #expect(throws: CancellationError.self) {
            try await task.value
        }
        #expect(!called.value)
    }
}

private final class HandlerBox: @unchecked Sendable {
    private let lock = NSLock()
    private var handler: (@Sendable ((any Error)?) -> Void)?

    var hasHandler: Bool {
        lock.lock()
        defer { lock.unlock() }
        return handler != nil
    }

    func store(_ handler: @escaping @Sendable ((any Error)?) -> Void) {
        lock.lock()
        self.handler = handler
        lock.unlock()
    }

    func invoke(with error: (any Error)?) {
        lock.lock()
        let handler = self.handler
        lock.unlock()
        handler?(error)
    }
}

private final class Flag: @unchecked Sendable {
    private let lock = NSLock()
    private var _value = false

    var value: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _value
    }

    func set() {
        lock.lock()
        _value = true
        lock.unlock()
    }
}

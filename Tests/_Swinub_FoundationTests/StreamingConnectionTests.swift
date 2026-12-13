import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore
import Testing

@testable import _Swinub_Foundation

@Suite
struct StreamingConnectionTests {
    private actor MockSocketState {
        var resumed = false
        var cancelled = false
        var sentCommands: [StreamingCommand] = []
        var pingCount = 0
        let shouldHangPing: Bool

        init(shouldHangPing: Bool) {
            self.shouldHangPing = shouldHangPing
        }

        func markResumed() { resumed = true }
        func markCancelled() { cancelled = true }
        func recordCommand(_ command: StreamingCommand) { sentCommands.append(command) }
        func recordPing() -> Bool {
            pingCount += 1
            return shouldHangPing
        }
    }

    private final class MockStreamingSocket: StreamingSocket, Sendable {
        let messages: AsyncThrowingStream<StreamingMessage, any Error>
        private let continuation: AsyncThrowingStream<StreamingMessage, any Error>.Continuation
        private let state: MockSocketState

        init(hangPing: Bool = false) {
            let (stream, continuation) = AsyncThrowingStream<StreamingMessage, any Error>.makeStream()
            self.messages = stream
            self.continuation = continuation
            self.state = MockSocketState(shouldHangPing: hangPing)
        }

        func resume() {
            let state = self.state
            Task { await state.markResumed() }
        }

        func cancel() {
            let state = self.state
            Task { await state.markCancelled() }
            continuation.finish(throwing: URLError(.cancelled))
        }

        func send(_ command: StreamingCommand) async throws {
            await state.recordCommand(command)
        }

        func ping() async throws {
            let hang = await state.recordPing()
            if hang {
                try await Task.sleep(for: .seconds(60))
            }
        }

        func yield(_ json: String) throws {
            let message = try JSONDecoder().decode(StreamingMessage.self, from: Data(json.utf8))
            continuation.yield(message)
        }

        func fail(with error: any Error = URLError(.networkConnectionLost)) {
            continuation.finish(throwing: error)
        }

        func sentCommands() async -> [StreamingCommand] {
            await state.sentCommands
        }

        func isCancelled() async -> Bool {
            await state.cancelled
        }
    }

    private final class SocketQueue: @unchecked Sendable {
        private let lock = NSLock()
        private var sockets: [MockStreamingSocket]
        private var created = 0

        init(_ sockets: [MockStreamingSocket]) {
            self.sockets = sockets
        }

        func next() -> MockStreamingSocket {
            lock.lock()
            defer { lock.unlock() }
            created += 1
            return sockets.isEmpty ? MockStreamingSocket() : sockets.removeFirst()
        }

        var createdCount: Int {
            lock.lock()
            defer { lock.unlock() }
            return created
        }
    }

    @Test func multiplexedURLRequestHasNoTrailingQuestionMark() throws {
        let authorization = Authorization(
            host: "mastodon.social",
            accountID: .init(rawValue: "1"),
            accessToken: "secret-token"
        )
        let request = ConnectV1Streaming(
            host: "streaming.mastodon.social",
            authorization: authorization
        )
        let urlRequest = try request.makeURLRequest()
        let url = try #require(urlRequest.url)
        #expect(url.absoluteString == "wss://streaming.mastodon.social/api/v1/streaming")
    }

    @Test func connectsSubscribesAndDeliversMessages() async throws {
        let socket = MockStreamingSocket()
        let connection = StreamingConnection(
            configuration: StreamingConfiguration(
                pingInterval: .zero,
                initialReconnectDelay: .milliseconds(10),
                maxReconnectDelay: .milliseconds(20),
                reconnectJitter: 0
            ),
            makeSocket: { socket }
        )

        await connection.subscribe(.user)
        await connection.subscribe(.publicLocal)

        var iterator = connection.events.makeAsyncIterator()
        await connection.start()

        var states: [StreamingState] = []
        while let event = await iterator.next() {
            if case .stateChanged(let state) = event {
                states.append(state)
                if state == .connected { break }
            }
        }

        #expect(states == [.connecting, .connected])
        let commands = await socket.sentCommands()
        #expect(Set(commands) == [.subscribe(.user), .subscribe(.publicLocal)])

        try socket.yield(#"{"stream":["user"],"event":"filters_changed"}"#)
        let messageEvent = await iterator.next()
        guard case .message(let message) = messageEvent else {
            Issue.record("Expected message event, got \(String(describing: messageEvent))")
            return
        }
        guard case .filtersChanged = message.event else {
            Issue.record("Expected filtersChanged, got \(message.event)")
            return
        }

        await connection.stop()
    }

    @Test func setSubscriptionsSendsOnlyDiffsWhenConnected() async throws {
        let socket = MockStreamingSocket()
        let connection = StreamingConnection(
            configuration: StreamingConfiguration(pingInterval: .zero),
            makeSocket: { socket }
        )

        await connection.subscribe(.user)

        var iterator = connection.events.makeAsyncIterator()
        await connection.start()

        while let event = await iterator.next() {
            if case .stateChanged(.connected) = event { break }
        }

        await connection.setSubscriptions([.user, .list(id: "7")])
        await connection.setSubscriptions([.list(id: "7")])

        let commands = await socket.sentCommands()
        #expect(
            commands == [
                .subscribe(.user),
                .subscribe(.list(id: "7")),
                .unsubscribe(.user),
            ]
        )

        await connection.stop()
    }

    @Test func reconnectsAfterDropAndResubscribes() async throws {
        let first = MockStreamingSocket()
        let second = MockStreamingSocket()
        let queue = SocketQueue([first, second])

        let connection = StreamingConnection(
            configuration: StreamingConfiguration(
                pingInterval: .zero,
                initialReconnectDelay: .milliseconds(10),
                maxReconnectDelay: .milliseconds(20),
                reconnectJitter: 0
            ),
            makeSocket: { queue.next() }
        )

        await connection.subscribe(.user)
        var iterator = connection.events.makeAsyncIterator()
        await connection.start()

        while let event = await iterator.next() {
            if case .stateChanged(.connected) = event { break }
        }

        first.fail()

        var seenReconnecting = false
        while let event = await iterator.next() {
            if case .stateChanged(let state) = event {
                if state == .reconnecting(attempt: 1) {
                    seenReconnecting = true
                }
                if seenReconnecting && state == .connected {
                    break
                }
            }
        }

        #expect(seenReconnecting)
        #expect(await second.sentCommands() == [.subscribe(.user)])

        await connection.stop()
    }

    @Test func pauseStopsReconnectAndResumeRestoresSubscriptions() async throws {
        let first = MockStreamingSocket()
        let second = MockStreamingSocket()
        let queue = SocketQueue([first, second])

        let connection = StreamingConnection(
            configuration: StreamingConfiguration(
                pingInterval: .zero,
                initialReconnectDelay: .milliseconds(10),
                maxReconnectDelay: .milliseconds(20),
                reconnectJitter: 0
            ),
            makeSocket: { queue.next() }
        )

        await connection.subscribe(.user)
        var iterator = connection.events.makeAsyncIterator()
        await connection.start()

        while let event = await iterator.next() {
            if case .stateChanged(.connected) = event { break }
        }

        await connection.pause()
        let pausedEvent = await iterator.next()
        guard case .stateChanged(.paused) = pausedEvent else {
            Issue.record("Expected paused state, got \(String(describing: pausedEvent))")
            return
        }

        // Wait briefly to confirm no automatic reconnect occurs while paused.
        try await Task.sleep(for: .milliseconds(50))
        #expect(queue.createdCount == 1)
        #expect(await connection.subscriptions == [.user])

        await connection.resume()
        while let event = await iterator.next() {
            if case .stateChanged(.connected) = event { break }
        }

        #expect(await second.sentCommands() == [.subscribe(.user)])
        await connection.stop()
    }

    @Test func pingTimeoutCancelsDeadSocketAndTriggersReconnect() async throws {
        let first = MockStreamingSocket(hangPing: true)
        let second = MockStreamingSocket()
        let queue = SocketQueue([first, second])

        let connection = StreamingConnection(
            configuration: StreamingConfiguration(
                pingInterval: .milliseconds(20),
                pongTimeout: .milliseconds(20),
                initialReconnectDelay: .milliseconds(10),
                maxReconnectDelay: .milliseconds(20),
                reconnectJitter: 0
            ),
            makeSocket: { queue.next() }
        )

        var iterator = connection.events.makeAsyncIterator()
        await connection.start()

        while let event = await iterator.next() {
            if case .stateChanged(.connected) = event { break }
        }

        var reconnected = false
        while let event = await iterator.next() {
            if case .stateChanged(.reconnecting) = event {
                reconnected = true
            }
            if reconnected, case .stateChanged(.connected) = event {
                break
            }
        }

        #expect(reconnected)
        #expect(await first.isCancelled())

        await connection.stop()
    }
}

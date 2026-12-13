import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

/// Connection lifecycle state for ``StreamingConnection``.
public enum StreamingState: Sendable, Equatable {
    /// Not connected and not attempting to reconnect.
    case disconnected
    /// Intentionally paused by the caller (for example while the app is in
    /// the background). Active subscriptions are preserved and re-subscribed
    /// on ``StreamingConnection/resume()``.
    case paused
    /// Opening the initial WebSocket connection.
    case connecting
    /// Connected and receiving events.
    case connected
    /// Waiting to reconnect after a connection drop or ping timeout.
    case reconnecting(attempt: Int)
}

/// Events emitted by ``StreamingConnection/events``.
public enum StreamingConnectionEvent: Sendable {
    case stateChanged(StreamingState)
    case message(StreamingMessage)
}

/// Timing configuration for keep-alive pings and reconnect backoff in
/// ``StreamingConnection``.
public struct StreamingConfiguration: Sendable, Equatable {
    /// Interval between WebSocket ping frames. Set to `.zero` to disable pings.
    public var pingInterval: Duration
    /// Maximum time to wait for a pong before treating the socket as dead.
    public var pongTimeout: Duration
    /// Initial delay before the first reconnect attempt.
    public var initialReconnectDelay: Duration
    /// Upper bound for exponential reconnect backoff.
    public var maxReconnectDelay: Duration
    /// Random jitter ratio applied to reconnect delays (`0.0...1.0`).
    public var reconnectJitter: Double

    public init(
        pingInterval: Duration = .seconds(30),
        pongTimeout: Duration = .seconds(10),
        initialReconnectDelay: Duration = .seconds(1),
        maxReconnectDelay: Duration = .seconds(60),
        reconnectJitter: Double = 0.2
    ) {
        self.pingInterval = pingInterval
        self.pongTimeout = pongTimeout
        self.initialReconnectDelay = initialReconnectDelay
        self.maxReconnectDelay = maxReconnectDelay
        self.reconnectJitter = min(max(reconnectJitter, 0), 1)
    }
}

/// A managed, auto-reconnecting WebSocket streaming connection that supports
/// multiplexed stream subscriptions, keep-alive pings, and intentional
/// pause/resume for app lifecycle transitions.
///
/// Following Swinub's session + request design, `StreamingConnection` is built
/// from a ``ConnectV1Streaming`` request and a ``StreamingSession`` rather than
/// owning account credentials itself.
public actor StreamingConnection {
    public nonisolated let events: AsyncStream<StreamingConnectionEvent>
    private let continuation: AsyncStream<StreamingConnectionEvent>.Continuation

    public private(set) var state: StreamingState = .disconnected
    public private(set) var subscriptions: Set<StreamingStreamQuery> = []

    private let configuration: StreamingConfiguration
    private let makeSocket: @Sendable () throws -> any StreamingSocket

    private var activeSocket: (any StreamingSocket)?
    private var runTask: Task<Void, Never>?
    private var sleepTask: Task<Void, Never>?
    private var generation: UInt64 = 0

    public init(
        request: ConnectV1Streaming,
        session: any StreamingSession,
        configuration: StreamingConfiguration = .init()
    ) {
        self.init(
            configuration: configuration,
            makeSocket: {
                try session.webSocketTask(for: request)
            }
        )
    }

    init(
        configuration: StreamingConfiguration = .init(),
        makeSocket: @escaping @Sendable () throws -> any StreamingSocket
    ) {
        let (stream, continuation) = AsyncStream<StreamingConnectionEvent>.makeStream()
        self.events = stream
        self.continuation = continuation
        self.configuration = configuration
        self.makeSocket = makeSocket
    }

    deinit {
        runTask?.cancel()
        sleepTask?.cancel()
        activeSocket?.cancel()
        continuation.finish()
    }

    /// Starts the connection loop if it is not already running.
    public func start() {
        switch state {
        case .connecting, .connected, .reconnecting:
            return
        case .disconnected, .paused:
            break
        }

        generation &+= 1
        let currentGeneration = generation
        runTask?.cancel()
        sleepTask?.cancel()
        sleepTask = nil
        runTask = Task {
            await self.connectionLoop(generation: currentGeneration)
        }
    }

    /// Intentionally closes the socket and stops automatic reconnection while
    /// keeping ``subscriptions`` intact for a later ``resume()``.
    ///
    /// Call this when the app enters the background.
    public func pause() {
        guard state != .paused && state != .disconnected else { return }
        tearDownActiveRun()
        setState(.paused)
    }

    /// Resumes a paused or disconnected connection, or triggers an immediate
    /// retry if currently waiting in reconnect backoff.
    ///
    /// Call this when the app returns to the foreground.
    public func resume() {
        switch state {
        case .paused, .disconnected:
            start()
        case .reconnecting:
            reconnectNow()
        case .connecting, .connected:
            break
        }
    }

    /// Closes the connection, stops automatic reconnection, and clears all
    /// subscriptions.
    public func stop() {
        tearDownActiveRun()
        subscriptions.removeAll()
        setState(.disconnected)
    }

    /// Cancels any active reconnect backoff wait so the next attempt runs
    /// immediately (for example when `NWPathMonitor` reports network recovery).
    public func reconnectNow() {
        sleepTask?.cancel()
    }

    /// Subscribes to a stream on this multiplexed connection.
    ///
    /// If not currently connected, the subscription is recorded and sent
    /// automatically as soon as the connection opens.
    public func subscribe(_ stream: StreamingStreamQuery) async {
        guard subscriptions.insert(stream).inserted else { return }
        await sendIfConnected(.subscribe(stream))
    }

    /// Unsubscribes from a stream on this multiplexed connection.
    public func unsubscribe(_ stream: StreamingStreamQuery) async {
        guard subscriptions.remove(stream) != nil else { return }
        await sendIfConnected(.unsubscribe(stream))
    }

    /// Replaces the active subscription set, sending only the added/removed
    /// commands when connected.
    public func setSubscriptions(_ newSubscriptions: Set<StreamingStreamQuery>) async {
        let removed = subscriptions.subtracting(newSubscriptions)
        let added = newSubscriptions.subtracting(subscriptions)
        subscriptions = newSubscriptions

        for stream in removed {
            await sendIfConnected(.unsubscribe(stream))
        }
        for stream in added {
            await sendIfConnected(.subscribe(stream))
        }
    }

    // MARK: - Private

    private func tearDownActiveRun() {
        generation &+= 1
        runTask?.cancel()
        runTask = nil
        sleepTask?.cancel()
        sleepTask = nil
        activeSocket?.cancel()
        activeSocket = nil
    }

    private func setState(_ newState: StreamingState) {
        guard state != newState else { return }
        state = newState
        continuation.yield(.stateChanged(newState))
    }

    private func sendIfConnected(_ command: StreamingCommand) async {
        guard state == .connected, let socket = activeSocket else { return }
        do {
            try await socket.send(command)
        } catch {
            socket.cancel()
        }
    }

    private func connectionLoop(generation: UInt64) async {
        var attempt = 0

        while !Task.isCancelled && self.generation == generation {
            setState(attempt == 0 ? .connecting : .reconnecting(attempt: attempt))

            let socket: any StreamingSocket
            do {
                socket = try makeSocket()
            } catch {
                guard !Task.isCancelled && self.generation == generation else { break }
                attempt += 1
                setState(.reconnecting(attempt: attempt))
                await sleepForReconnect(attempt: attempt, generation: generation)
                continue
            }

            activeSocket = socket
            socket.resume()

            var subscribedSuccessfully = true
            for stream in subscriptions {
                guard !Task.isCancelled && self.generation == generation else {
                    subscribedSuccessfully = false
                    break
                }
                do {
                    try await socket.send(.subscribe(stream))
                } catch {
                    subscribedSuccessfully = false
                    break
                }
            }

            guard subscribedSuccessfully, !Task.isCancelled, self.generation == generation else {
                socket.cancel()
                if self.generation == generation {
                    activeSocket = nil
                }
                guard !Task.isCancelled && self.generation == generation else { break }
                attempt += 1
                setState(.reconnecting(attempt: attempt))
                await sleepForReconnect(attempt: attempt, generation: generation)
                continue
            }

            attempt = 0
            setState(.connected)

            let pingTask = startPingTask(for: socket)

            do {
                for try await message in socket.messages {
                    guard !Task.isCancelled && self.generation == generation else { break }
                    continuation.yield(.message(message))
                }
            } catch {
                // Connection closed or failed; fall through to cleanup and reconnect.
            }

            pingTask?.cancel()
            socket.cancel()
            if self.generation == generation {
                activeSocket = nil
            }

            guard !Task.isCancelled && self.generation == generation else { break }

            attempt += 1
            setState(.reconnecting(attempt: attempt))
            await sleepForReconnect(attempt: attempt, generation: generation)
        }
    }

    private func startPingTask(for socket: any StreamingSocket) -> Task<Void, Never>? {
        guard configuration.pingInterval > .zero else { return nil }
        let interval = configuration.pingInterval
        let timeout = configuration.pongTimeout
        return Task {
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: interval)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                let alive = await Self.performPing(socket: socket, timeout: timeout)
                if !alive {
                    socket.cancel()
                    return
                }
            }
        }
    }

    private static func performPing(
        socket: any StreamingSocket,
        timeout: Duration
    ) async -> Bool {
        await withTaskGroup(of: Bool.self) { group in
            group.addTask {
                do {
                    try await socket.ping()
                    return true
                } catch {
                    return false
                }
            }
            group.addTask {
                do {
                    try await Task.sleep(for: timeout)
                    return false
                } catch {
                    return false
                }
            }
            let result = await group.next() ?? false
            group.cancelAll()
            return result
        }
    }

    private func sleepForReconnect(attempt: Int, generation: UInt64) async {
        let delay = reconnectDelay(for: attempt)
        guard delay > .zero else { return }
        let task = Task<Void, Never> {
            _ = try? await Task.sleep(for: delay)
        }
        sleepTask = task
        await task.value
        if self.generation == generation {
            sleepTask = nil
        }
    }

    func reconnectDelay(for attempt: Int) -> Duration {
        let base = Self.seconds(from: configuration.initialReconnectDelay)
        let cap = Self.seconds(from: configuration.maxReconnectDelay)
        guard base > 0, cap > 0 else { return .zero }

        let shift = min(max(attempt - 1, 0), 30)
        let multiplier = Double(1 << shift)
        let raw = min(base * multiplier, cap)
        let jitter = configuration.reconnectJitter
        guard jitter > 0 else { return .seconds(raw) }

        let factor = Double.random(in: (1 - jitter)...(1 + jitter))
        return .seconds(min(raw * factor, cap))
    }

    private static func seconds(from duration: Duration) -> Double {
        let (seconds, attoseconds) = duration.components
        return Double(seconds) + Double(attoseconds) / 1e18
    }
}

# Streaming

Swinub provides two layers for Mastodon's WebSocket Streaming API:

- **`StreamingConnection`** — high-level managed connection supporting
  multiplexed subscriptions (`subscribe`/`unsubscribe`), periodic keep-alive
  pings, exponential backoff reconnection, and intentional `pause()`/`resume()`
  for app lifecycle transitions.
- **`WebSocketTask`** — thin, one-shot wrapper around `URLSessionWebSocketTask`
  when you only need a single stream or want to manage reconnection yourself.

Both layers build on `ConnectV1Streaming` and `StreamingSession`, keeping
credentials in the request value rather than introducing a `Client` type.

## Quick start (`StreamingConnection`)

Create a `ConnectV1Streaming` request (without a `stream:` query parameter for
multiplexing) and open a `StreamingConnection` from your `StreamingSession`:

```swift
import Swinub

let request = ConnectV1Streaming(authorization: authorization)
let connection = URLSession.shared.streamingConnection(for: request)

await connection.setSubscriptions([.user, .publicLocal])
await connection.start()

for await event in connection.events {
    switch event {
    case .stateChanged(.connected):
        // Initial connection, reconnect, or foreground resume.
        // Backfill missed posts via REST (for example using `since_id`) here.
        break
    case .message(let message):
        switch message.event {
        case .update(let status):
            print(message.streams, status.id)
        case .delete(let statusID):
            print("deleted:", statusID)
        case .notification(let notification):
            print("notification:", notification.id)
        case .statusUpdate(let status):
            print("edited:", status.id)
        default:
            break
        }
    case .stateChanged:
        break
    }
}
```

The access token is always sent in the `Authorization: Bearer` header, never
in the URL query string.

## Streaming host discovery

Some Mastodon instances serve WebSockets from a dedicated host (for example
`streaming.mastodon.social`) rather than the REST API host. Fetch the instance
metadata first and pass the host from `configuration.urls.streaming` to
`ConnectV1Streaming(host:authorization:)`:

```swift
let (instance, _) = try await URLSession.shared.response(
    for: GetV2Instance(host: authorization.host)
)
let streamingHost = instance.configuration.urls?.streaming
    .flatMap { URL(string: $0)?.host() } ?? authorization.host

let request = ConnectV1Streaming(
    host: streamingHost,
    authorization: authorization
)
```

When an explicit `host:` is passed, `ConnectV1Streaming` preserves it even when
`authorization` carries a different API host.

## Managing multiple timelines (multiplexing)

A single `StreamingConnection` can watch multiple timelines on the same account
simultaneously:

```swift
await connection.subscribe(.user)
await connection.subscribe(.list(id: "42"))
await connection.subscribe(.hashtagLocal(tag: "swift"))
await connection.unsubscribe(.publicLocal)
```

Or synchronize against your current set of pinned/visible timelines in one
call — only the added and removed commands are sent over the wire:

```swift
await connection.setSubscriptions([.user, .list(id: "42")])
```

Subscriptions can be updated before `start()`, while paused, or while
reconnecting. `StreamingConnection` stores the active set and automatically
re-sends `subscribe` for every entry whenever the socket (re)connects.

Incoming `StreamingMessage` values carry `message.streams: [StreamKind]` so
you can route each event to the matching timeline.

## Background and network lifecycle (iOS)

iOS suspends sockets shortly after an app enters the background. Rather than
leaving a socket open until the OS aborts it (or letting reconnect backoff run
in the background), drive `StreamingConnection` from your app's lifecycle:

- **Entering background (`didEnterBackground` / `scenePhase == .background`)**:
  Call `await connection.pause()`. This closes the active socket and stops
  automatic reconnection while keeping `subscriptions` intact. (You can
  optionally delay a few seconds before pausing so brief app switches keep the
  connection alive.)
- **Returning to foreground (`willEnterForeground` / `scenePhase == .active`)**:
  Call `await connection.resume()`. This reconnects, re-subscribes all
  preserved streams, and emits `.stateChanged(.connected)` so you can backfill
  missed posts via REST.
- **Network recovery (`NWPathMonitor`)**:
  Call `await connection.reconnectNow()` to cancel any in-flight backoff delay
  and retry immediately.
- **Logout / account removal**:
  Call `await connection.stop()` to disconnect and clear all subscriptions.

## Configuration

Tune keep-alive pings and reconnect backoff with `StreamingConfiguration`:

```swift
let configuration = StreamingConfiguration(
    pingInterval: .seconds(30),       // set to .zero to disable pings
    pongTimeout: .seconds(10),
    initialReconnectDelay: .seconds(1),
    maxReconnectDelay: .seconds(60),
    reconnectJitter: 0.2
)

let connection = URLSession.shared.streamingConnection(
    for: request,
    configuration: configuration
)
```

If a ping does not receive a pong within `pongTimeout`, the socket is treated
as half-open, cancelled, and reconnected automatically.

## Low-level API (`WebSocketTask`)

If you only need a single one-shot stream or want to implement your own
reconnection loop, use `StreamingSession.webSocketTask(for:)` directly:

```swift
let request = ConnectV1Streaming(authorization: authorization, stream: .user)
let task = try URLSession.shared.webSocketTask(for: request)
task.resume()

for try await message in task.messages {
    if case .update(let status) = message.event {
        print(status.id)
    }
}
```

- Cancelling the consuming Swift `Task` automatically cancels the underlying
  `URLSessionWebSocketTask`.
- Binary frames and individual messages that fail to decode are skipped so one
  malformed payload does not terminate the stream; transport errors and socket
  closure throw to the consumer.
- `task.send(_: StreamingCommand)` and `task.ping()` are also available on
  `WebSocketTask` directly.

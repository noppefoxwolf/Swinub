# Swinub

[![Swift Package Manager Test](https://github.com/noppefoxwolf/Swinub/actions/workflows/workflow.yml/badge.svg)](https://github.com/noppefoxwolf/Swinub/actions/workflows/workflow.yml)

Swinub is a simple Mastodon API library for Swift. Each API endpoint is a
typed request value, and a session executes it and decodes the response into
the endpoint's `Response` type.

## Install

Upgrading from 0.2.x? See the [migration guide](MIGRATION.md).

Add Swinub to your package dependencies:

```swift
let package = Package(
    dependencies: [
        .package(url: "https://github.com/noppefoxwolf/Swinub", from: "0.4.0")
    ],
    targets: [
        .target(
            name: "YourTarget",
            dependencies: [
                .product(name: "Swinub", package: "Swinub")
            ]
        )
    ]
)
```

## Which product to import

| Product | Platforms | Contents |
| --- | --- | --- |
| `Swinub` | iOS, macOS, Linux | Umbrella product that re-exports `SwinubCore` and `_Swinub_Foundation`. Import this for normal app use. |
| `SwinubCore` | iOS, macOS, Linux | Entities, endpoint request definitions, request building, and response decoding. No transport: it does not talk to the network by itself. |
| `_Swinub_Foundation` | iOS, macOS, Linux | The `URLSession` transport: `EndpointSession` conformance for HTTP requests and WebSocket streaming. |
| `_Swinub_AuthenticationServices` | iOS, macOS | OAuth helpers built on AuthenticationServices. |
| `_Swinub_CoreTransferable` | iOS, macOS | `Transferable` conveniences for multipart uploads. |

The `Swinub` umbrella product is available on Linux too; it re-exports
`SwinubCore` and `_Swinub_Foundation`. Only
`_Swinub_AuthenticationServices` and `_Swinub_CoreTransferable` are
Apple-platform only. If you want the layers separately, depend on and
import them directly:

```swift
import SwinubCore
import _Swinub_Foundation
```

## Usage

Create an `Authorization` with the instance host and an OAuth access token.
The host is the bare instance host (optionally with a port), without a
scheme or path. Set your own `userAgent` so instances can tell your app
apart: the default (`dev.noppe.Swinub`) is shared by every consumer that
does not set one.

```swift
import Swinub

let authorization = Authorization(
    host: "mastodon.social",
    accountID: .init(rawValue: "123456"),
    accessToken: "<access token>",
    userAgent: "YourApp/1.0"
)

let request = GetV1TimelinesHome(authorization: authorization)
let (statuses, httpResponse) = try await URLSession.shared.response(for: request)
```

`response(for:)` returns the decoded response together with the
`HTTPResponse`, so status, rate-limit, and `Link` headers stay accessible.
`SwinubDefaults.session` holds a replaceable default `EndpointSession` if you prefer
not to pass `URLSession.shared` around. Replace the defaults at most once,
at app launch, before any request runs; code that needs a specific session
should receive one by injection instead.

### Design: session + request, no Client type

Swinub deliberately has no `Client` type that bundles a host and
credentials. An endpoint request is a self-contained value: it carries its
`Authorization` (host, access token, user agent), or a bare `host:` for
unauthenticated endpoints, together with its parameters. A session is only
the transport that executes the request and decodes the response:

```swift
let request = GetV1TimelinesHome(authorization: authorization)
let (statuses, httpResponse) = try await URLSession.shared.response(for: request)
```

Keeping connection details in the request value means a request can be
built, stored, logged, and handed to any `EndpointSession` without hidden
state, and switching accounts or instances is just building the next
request with a different `Authorization`. If you want a client-like
convenience, wrap `Authorization` and a session in your own type; the
library does not prescribe one.

### Pagination

`httpResponse.cursors` gives the `max_id`/`min_id` cursors from the `Link`
header. For offset-based endpoints (search, trends, directory, ...), use
`httpResponse.paginationLinks`, which preserves the full `next`/`prev`
links and their query items:

```swift
let links = httpResponse.paginationLinks
let nextOffset = links.next?.offset
let nextQueryItems = links.next?.queryItems
```

### Rate limits

`httpResponse.rateLimit` parses the `X-RateLimit-Limit`,
`X-RateLimit-Remaining`, and `X-RateLimit-Reset` headers into a typed
`RateLimit` (`limit`/`remaining` as `Int?`, `reset` as `Date?`), or `nil`
when the response carries none of them. It is available on the
`HTTPResponse` inside a thrown `SwinubError` too, so a `429` handler can
read `reset` without digging through header fields.

### Streaming

Use `StreamingConnection` for an always-on, multiplexed WebSocket connection
with keep-alive pings, automatic reconnection, and explicit `pause()`/`resume()`
for app lifecycle transitions:

```swift
let request = ConnectV1Streaming(authorization: authorization)
let connection = URLSession.shared.streamingConnection(for: request)

await connection.setSubscriptions([.user, .publicLocal])
await connection.start()

for await event in connection.events {
    switch event {
    case .stateChanged(.connected):
        // Initial connect, reconnect, or foreground resume.
        break
    case .message(let message):
        if case .update(let status) = message.event {
            print(status.id)
        }
    case .stateChanged:
        break
    }
}
```

The access token is sent in the `Authorization: Bearer` header, not in the
URL. See [docs/Streaming.md](docs/Streaming.md) for streaming host discovery,
background/foreground lifecycle (`pause()`/`resume()`), configuration, and
the low-level `WebSocketTask` API.

### Custom endpoints

Endpoint bodies are `EndpointRequestBody` values. A JSON body carries
already-encoded `Data`, so encode your parameters at the endpoint:

```swift
struct Parameters: Encodable {
    let name: String
}

var body: EndpointRequestBody? {
    .json(try! JSONEncoder().encode(Parameters(name: "example")))
}
```

## Naming conventions

Endpoint types are named after the HTTP method, API version, and resource
path (`GetV1StatusesContext` for `GET /api/v1/statuses/:id/context`).
Collection segments keep the plural form used in the path; when an endpoint
addresses exactly one resource and the collection name would collide or
mislead, the final segment is singular (`GetV1Status`, `GetV1Poll`,
`GetV1Tag`). In endpoint initializers, a single ID parameter is labeled
`id:` (multiple IDs keep named labels such as `filterID:`/`statusID:`), and
`authorization:` always comes last.

## Known limitations

- **No `Idempotency-Key` support.** Endpoints cannot add arbitrary
  headers, so there is currently no way to send an `Idempotency-Key`
  when creating a status. Retrying a request whose response was lost can
  therefore post twice. This is a known constraint, recorded here rather
  than papered over with a speculative header API; it needs a deliberate
  design (for example a `headers` property on endpoints) if it is added.
- **Host strings are not normalized.** `Authorization.host` (and the
  `host:` of unauthenticated endpoints) must be a bare host, optionally
  with a port (`mastodon.social`, `localhost:3000`). Passing a scheme or
  a path (`https://mastodon.social`) will not produce a valid request
  URL.

## Apps Using

<p float="left">
    <a href="https://apps.apple.com/app/id1668645019"><img src="https://github.com/noppefoxwolf/markdown-resources/blob/main/app-icons/dev.noppe.snowfox.png" height="65"></a>
</p>

## License

Swinub is available under the MIT license. See the LICENSE file for more info.

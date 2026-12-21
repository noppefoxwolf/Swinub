# Migrating from 0.3.x to 0.4.0

Swinub 0.4.0 is a breaking release focused on public API naming consistency
and stronger ID typing. No compatibility aliases are kept. It also includes
OAuth PKCE (`S256`), `state` validation, and authorization server metadata
discovery (`/.well-known/oauth-authorization-server`).

```swift
// Package.swift
.package(url: "https://github.com/noppefoxwolf/Swinub", from: "0.4.0")
```

## API endpoint request renames

Singular/plural and `ByID` suffixes were unified across single-resource endpoints:

| 0.3.x | 0.4.0 |
| --- | --- |
| `PutV1Statuses` | `PutV1Status` |
| `DeleteV1Statuses` | `DeleteV1Status` |
| `PostV1Lists` | `PostV1List` |
| `PostV1Circles` | `PostV1Circle` |
| `PostV1Antennas` | `PostV1Antenna` |
| `PostV1BookmarkCategories` | `PostV1BookmarkCategory` |
| `PutV1StatusesEmojiReactions` | `PutV1StatusesEmojiReaction` |
| `GetV1AccountsByID` | `GetV1Account` |
| `GetV1NotificationsByID` | `GetV1Notification` |

## Entity and Streaming renames

Generic types were nested under `InstanceV2` (matching `NodeInfo.Usage` and
`InstanceV1.URLs`), shared instance types were prefixed with `Instance`, and
redundant or verb-form names were cleaned up:

| 0.3.x | 0.4.0 |
| --- | --- |
| `Translate` | `StatusTranslation` |
| `APIVersions` | `InstanceV2.APIVersions` |
| `Usage` | `InstanceV2.Usage` |
| `Registrations` | `InstanceV2.Registrations` |
| `Contact` | `InstanceV2.Contact` |
| `Thumbnail` | `InstanceV2.Thumbnail` |
| `Rule` | `InstanceRule` |
| `Stats` | `InstanceStats` |
| `StreamKind` | `StreamingKind` |
| `StreamingStreamQuery` | `StreamQuery` |
| `WebAuthenticationSessionDataFactory` | `OAuthAuthorizationURLBuilder` |
| `PaginationLinks.Link.queryValue(forName:)` | `PaginationLinks.Link.value(for:)` |

## Strongly typed IDs and `id` property unification

Several endpoints now use `id` instead of an entity-specific stored property
name, and remaining `String` IDs now use typed `*.ID` values:

| Endpoint | 0.3.x | 0.4.0 |
| --- | --- | --- |
| `GetV1Media` | `mediaAttachmentID` (internal) | `id` |
| `GetV1Notification` | `notificationID: Notification.ID` | `id: Notification.ID` |
| `GetV1ListsAccounts` | `id: String` / `listID: String` | `id: List.ID` |
| `DeleteV1Filter` | `id: String` / `filterID: String` | `id: FilterV1.ID` |
| `DeleteV2Filter` | `id: String` / `filterID: String` | `id: Filter.ID` |
| `GetV2FilterKeywords` | `id: String` / `filterID: String` | `id: Filter.ID` |
| `GetV2FilterStatuses` | `id: String` / `filterID: String` | `id: Filter.ID` |
| `PostV2FilterStatuses` | `filterID: String` | `filterID: Filter.ID` |

## File layout changes (no API impact)

Co-located response entities and link decoder types were split into dedicated
files matching their primary type name:

- `Entity/StatusContext.swift`
- `Entity/StatusTranslation.swift`
- `Entity/GetWellKnownNodeInfoResponse.swift`
- `Entity/OAuthAuthorizationServerMetadata.swift`
- `Extensions/PaginationLinks.swift`
- `Extensions/ResponseHeaderLinkDecoder.swift`

---

# Migrating from 0.2.x to 0.3.0

Swinub 0.3.0 is a breaking release. The package was split into layered
targets, minimum OS versions were raised, public API naming was unified,
and a large set of missing Mastodon, Fedibird, and Kmyblue endpoints was
added. Wire format is unchanged except where noted under
[Behavior changes](#behavior-changes).

If you only `import Swinub` and use endpoint requests through
`URLSession.shared.response(for:)`, most call sites keep working after
fixing renamed types and argument labels (see
[Renamed types and parameters](#renamed-types-and-parameters)).

## Platforms

Minimum OS versions are now **iOS 18.2 / macOS 15.2** (was iOS 16 /
macOS 15). Apps supporting older OS versions must stay on 0.2.8.

The `CoreTransferableBackport` dependency was removed; the official
CoreTransferable APIs (`exported(as:)`, `exportedContentTypes()`,
`suggestedFilename`, available since iOS 18.2 / macOS 15.2) are used
instead. `swift-http-types` was updated from 1.5.1 to **1.8.0**.

```swift
// Package.swift
.package(url: "https://github.com/noppefoxwolf/Swinub", from: "0.3.0")
```

## Targets and imports

The single `Swinub` target was split into layers, following the Apple
overlay naming format (`_Base_Framework`):

| Product | Platforms | Contents |
| --- | --- | --- |
| `Swinub` | iOS, macOS, Linux | Umbrella; re-exports `SwinubCore` and `_Swinub_Foundation` |
| `SwinubCore` | iOS, macOS, Linux | Entities, endpoint definitions, request building, decoding. No transport |
| `_Swinub_Foundation` | iOS, macOS, Linux | `URLSession` HTTP transport and WebSocket streaming execution |
| `_Swinub_AuthenticationServices` | iOS, macOS | OAuth helpers built on AuthenticationServices |
| `_Swinub_CoreTransferable` | iOS, macOS | `Transferable` conveniences for multipart uploads |

Module renames:

```swift
// Before
import SwinubStreaming
import SwinubAuthenticationServices

// After
import _Swinub_Foundation              // streaming execution
import SwinubCore                      // streaming event/message types
import _Swinub_AuthenticationServices
```

Product names changed accordingly: the `SwinubStreaming` product is gone,
and `SwinubAuthenticationServices` is now `_Swinub_AuthenticationServices`.
`import Swinub` keeps working and now also works on Linux. CI is Linux
only; the Apple-only targets are not compile-checked by CI.

There is intentionally no Client type: an endpoint request is a
self-contained value carrying its `Authorization`/host, and a session
executes it. See "Design: session + request, no Client type" in the
README.

## Multipart uploads and Transferable

Multipart endpoints no longer require `Transferable`. In `SwinubCore`
they take `MultipartFormItem.Part` (data + filename + content type), so
they work on Linux and without CoreTransferable:

```swift
// Before (Transferable required)
let request = PostV2Media(media: image, authorization: authorization)

// After (core, Data-based)
let part = MultipartFormItem.Part(
    data: imageData,
    filename: "image.png",
    contentType: "image/png"
)
let request = PostV2Media(file: part, authorization: authorization)
```

`Transferable` support is additive convenience in
`_Swinub_CoreTransferable`. Conversion is deferred until the request
body is assembled, so these initializers are synchronous:

```swift
import _Swinub_CoreTransferable

let request = PostV2Media(media: image, authorization: authorization)

var update = PatchV1AccountsUpdateCredentials(authorization: authorization)
update.avatar = MultipartFormItem.Part(avatarImage)
update.header = MultipartFormItem.Part(headerImage)
```

`PatchV1AccountsUpdateCredentials.avatar` / `.header` changed from
`(any Transferable & Sendable)?` to `MultipartFormItem.Part?`.
`MultipartFormItem.Part` is a lazily loaded value: it no longer exposes
`data` / `filename` / `contentType`, and custom deferred parts can be
created with `MultipartFormItem.Part(load:)`.

## Renamed types and parameters

Naming was unified across the public API. Rules: `ID`/`URL`/`URI`
acronym casing everywhere; an endpoint taking a single ID labels it
`id:` (multiple IDs keep named labels); `authorization:` is always the
last initializer parameter; endpoint names mirror the URL path
(singular for one resource, plural for collections); abbreviations are
spelled out (`q:` → `query:`, `lang:` → `language:`); the instance is
always `host` (a domain block/subscription target keeps `domain:`).

Representative renames (not exhaustive — the compiler will point at the
rest):

| Before | After |
| --- | --- |
| `clientId`, `redirectUri`, `staticUrl`, `inReplyToId` | `clientID`, `redirectURI`, `staticURL`, `inReplyToID` |
| `Authorization.oauthToken` | `Authorization.accessToken` |
| `PostV1StatusesPin(statusID:authorization:)` | `PostV1StatusesPin(id:authorization:)` |
| `GetV1StatusesStatus` | `GetV1Status` |
| `GetV1Polls`, `PostV1PollsVotes` | `GetV1Poll`, `PostV1PollVotes` |
| `PostV1ConversationsRead` | `PostV1ConversationRead` |
| `PostV1TagsFollow` / `PostV1TagsUnfollow` | `PostV1TagFollow` / `PostV1TagUnfollow` |
| `GetV1TagsByID` | `GetV1Tag` |
| `GetV1Account*` | `GetV1Accounts*` |
| `GetV1TimelinesEmojiReactions` | `GetV1EmojiReactions` |
| `EmojiReactionedBy` | `EmojiReactedBy` |
| `DomainSubscribes` / `DomainSubscribe` | `DomainSubscriptions` / `DomainSubscription` |
| `VerifyCredentialAccount` | `VerifyCredentialsAccount` |
| `Preference` | `Preferences` |
| `FamiliarFollowers` | `FamiliarFollowersResult` |
| `GroupedNotificationsResults` | `GroupedNotificationsResult` |
| `KeywordsAttribute` | `FilterKeywordInput` |
| `TrendsLink` | `TrendLink` |
| `Nodeinfo` | `NodeInfo` |
| `Event` / `Message` / `Stream` | `StreamingEvent` / `StreamingMessage` / `StreamKind` |
| `Scope` | `OAuthScope` |
| `Search` | `SearchResults` |
| `Session` | `EndpointSession` |
| `Application` | `MastodonApplication` |
| `GeneralError` | `MessageError` |
| `PrevCursor` / `prevCursor` | `PreviousCursor` / `previousCursor` |
| `MapHTTPEndpointRequest` | `MappedHTTPEndpointRequest` |
| `OAuthOutOfBandAuthenticationService` | `OAuthAuthenticationService` |
| `OAuthOutOfBandAuthorizationRequest` | `OAuthAuthorizationRequest` |
| `EndpointRequest.AuthorizationType` | `AuthorizationValue` |
| `exchangeCode(_:for:)` | `exchange(code:for:)` |
| `HTTPResponse.link()` | `HTTPResponse.cursors` |
| `EndpointRequest.authority` | `EndpointRequest.host` |

Removed:

- `GetV1Trends` — duplicated the deprecated `GET /api/v1/trends`; use
  `GetV1TrendsTags`.
- The 23 per-endpoint empty response structs
  (`DeleteV1StatusesResponse`, `PostOAuthRevokeResponse`, …) — those
  endpoints now respond with the shared `EmptyResponse`.
- `URLSessionTask.State.string` and
  `URLSessionWebSocketTask.CloseCode.string` extensions.
- `NonFrozenEnum` — `fedibirdCapabilities` is now
  `[FedibirdCapability]?`.
- The public `KeyedDecodingContainer.decodeIfPresent` overloads for
  `URL` and `[EmojiReaction]` — importing Swinub no longer changes
  decoding behavior in your code.

Endpoint stored properties that are only set in `init` are now `let`;
post-init configuration properties (pagination cursors, `limit`,
optional filters) remain `var`.

## Behavior changes

- **DELETE bodies are sent.** The transport previously dropped the body
  of DELETE requests; body-carrying endpoints such as
  `DeleteV1ListAccounts` and `DeleteV1DomainBlocks` now send their JSON.
- **Streaming survives bad messages.** Binary messages and messages that
  fail to decode (unknown events, incompatible payloads) are skipped
  instead of silently ending the stream. The stream ends only on
  connection close/error or task cancellation, and those errors throw.
- **Streaming authentication** uses the `Authorization: Bearer` header
  only; the duplicated `access_token` query item is gone, so tokens no
  longer appear in request URLs/logs.
- **Streaming payloads are kept.** `announcementReaction`,
  `announcementDelete`, `encryptedMessage`, and `unknown` events now
  carry their payloads (`unknown(name:payload:)`).
- **Unknown server values decode.** `StreamKind`, `FedibirdCapability`,
  and `QuoteState` are `RawRepresentable` structs instead of closed
  enums (member access like `.user` is unchanged; exhaustive `switch`es
  need a `default`). `StreamingMessage.stream` became
  `streams: [StreamKind]`.
- **Date decoding** accepts ISO 8601 timestamps with or without
  fractional seconds. `lastStatusAt` stays `String?` because Mastodon
  returns a date only there.
- **`EndpointRequestBody.json`** now carries `Data` instead of `Any`.
  Custom endpoints encode with `JSONEncoder` and pass the data:

  ```swift
  // Before
  var body: EndpointRequestBody { .json(["status": text]) }

  // After
  var body: EndpointRequestBody {
      .json(try! JSONEncoder().encode(["status": text]))
  }
  ```

- **Empty responses:** an empty or whitespace-only body decodes as `{}`
  for `EmptyResponse` endpoints, so `204 No Content` no longer fails a
  successful request.
- **Multipart:** the boundary is generated per request
  (`SwinubBoundary-<UUID>`) instead of the fixed `__boundary__`; string
  parts use `text/plain; charset=utf-8`; quotes/CR/LF/NUL in filenames
  are stripped.
- **Optional fields:** `PostV1Apps` and the filter endpoints omit
  `website`/`expires_in` instead of sending `null` when unset.
- **`ASWebAuthenticationSession.authenticate`** is now
  `async throws -> URL` instead of returning an `AsyncThrowingStream`.
  `OAuthAuthenticationService.init(session:)` now requires the session
  argument (pass `URLSession.shared` via the `Swinub` umbrella or
  `_Swinub_Foundation`).
- **`StreamingEndpointRequest`** no longer requires `makeURLRequest()`;
  it requires `url`/`queryItems`/`headerFields`. `makeURLRequest()` is
  available from `_Swinub_Foundation` with the same signature.
- **`MappedHTTPEndpointRequest`** forwards `queryItems` from the base
  request, and its `Response` constraint is `Decodable & Sendable`
  (was `Codable & Sendable`).

## New APIs

Additive, no migration needed:

- **Pagination:** `HTTPResponse.paginationLinks` returns the full
  `next`/`prev` links with every query item preserved, plus `offset` /
  `OffsetCursor` for offset-based endpoints (search, trends, directory,
  followed tags). `HTTPResponse.rateLimit` gives typed access to the
  `X-RateLimit-*` headers.
- **IDs:** the `MastodonID` protocol unifies all entity `ID` types
  (bare-string `Codable`; numeric IDs also decode). ID types remain
  mutually distinct.
- **Polls:** `PostV1Statuses.Parameters.pollMultiple` enables
  multiple-choice polls.
- **Mastodon endpoints:** conversations, domain blocks, notification
  clear/dismiss/unread-count, notification policy and grouped
  notifications, poll fetch, push subscription deletion, media update,
  announcement dismiss/reactions, featured tags, endorsements,
  familiar followers, account note and registration, directory,
  suggestions v1, generic search v1/v2, instance activity/rules/
  extended description/terms of service/translation languages/domain
  blocks, status edit history and quotes, filter v2 keywords/statuses.
  (Markers and followed tags already shipped in 0.2.8.)
- **Fedibird extensions:** keyword subscriptions, favourite
  domains/tags, follow tags, circles, group/personal timelines, group
  directory, list favourites/subscribers, hashtag mutes, emoji
  reaction list/catalog, status expire, `referred_by`/`mentioned_by`,
  conversation unread, account conversations.
- **Kmyblue extensions:** antennas (CRUD, accounts/domains/keywords/
  tags and excludes, timeline), circles, bookmark categories, reaction
  deck, list favourites, own emoji reactions.
- Every public type now carries a doc comment linking the official
  Mastodon API documentation (or the Fedibird/Kmyblue origin for
  extensions).

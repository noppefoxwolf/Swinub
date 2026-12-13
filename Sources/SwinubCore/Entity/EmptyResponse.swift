/// Response type for endpoints that return no meaningful body
/// (for example `DELETE /api/v1/statuses/:id` or `POST /oauth/revoke`).
///
/// Servers normally answer these with `{}`, but some answer `204 No
/// Content` with an empty body; the default `EndpointRequest.decode(_:)`
/// treats an empty body as `{}` for this type so both succeed.
public struct EmptyResponse: Codable, Equatable, Hashable, Sendable {
    public init() {}
}

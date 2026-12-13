/// Namespace for shared default sessions.
///
/// The concrete defaults live in the transport layer (`_Swinub_Foundation`):
/// `SwinubDefaults.session` for HTTP and `SwinubDefaults.streamingSession`
/// for WebSocket streaming.
///
/// These are process-wide mutable defaults. Replace them at most once, at
/// app launch, before any request runs — for example to install a
/// `URLSession` with custom configuration. Code that needs a specific
/// session should receive an `EndpointSession`/`StreamingSession` by
/// injection instead of reading or replacing these defaults, so its
/// dependency stays visible.
public enum SwinubDefaults {}

/// Host and credentials used to authorize API requests.
///
/// `host` is the bare instance host (optionally with a port), without a
/// scheme or path: `mastodon.social`, not `https://mastodon.social`.
/// Set your own `userAgent` so instances can tell your app apart; the
/// default is shared by every consumer that does not set one.
public struct Authorization: Sendable {
    public init(
        host: String,
        accountID: Account.ID,
        accessToken: String,
        userAgent: String = "dev.noppe.Swinub"
    ) {
        self.host = host
        self.accountID = accountID
        self.accessToken = accessToken
        self.userAgent = userAgent
    }

    public let host: String
    public let accountID: Account.ID
    public let accessToken: String
    public let userAgent: String
}

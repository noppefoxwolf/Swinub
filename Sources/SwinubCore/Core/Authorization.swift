/// Host and credentials used to authorize API requests.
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

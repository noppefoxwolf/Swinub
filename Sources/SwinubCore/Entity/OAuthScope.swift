/// - SeeAlso: https://docs.joinmastodon.org/api/oauth-scopes/
public enum OAuthScope: String, CaseIterable, Sendable {
    case read
    case write
    case follow
    case push
}

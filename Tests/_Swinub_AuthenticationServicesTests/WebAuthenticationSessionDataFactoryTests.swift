import Foundation
import SwinubCore
import Testing

@testable import _Swinub_AuthenticationServices

@Suite("WebAuthenticationSessionDataFactoryTests")
struct WebAuthenticationSessionDataFactoryTests {
    @Test func makeURL() async throws {
        let factory = WebAuthenticationSessionDataFactory(
            host: "",
            clientID: "",
            redirectURI: "",
            scopes: []
        )
        let url = try factory.makeURL(
            locale: Locale(
                languageCode: .japanese,
                languageRegion: .japan
            )
        )
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let lang = try #require(components?.queryItems?.first(where: { $0.name == "lang" })?.value)
        #expect(lang == "ja_JP")
        #expect(components?.queryItems?.first(where: { $0.name == "code_challenge" }) == nil)
        #expect(components?.queryItems?.first(where: { $0.name == "code_challenge_method" }) == nil)
        #expect(components?.queryItems?.first(where: { $0.name == "state" }) == nil)
    }

    @Test func makeURLWithPKCEAndState() throws {
        let pkce = try OAuthPKCE(codeVerifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        let factory = WebAuthenticationSessionDataFactory(
            host: "mastodon.social",
            clientID: "client-id",
            redirectURI: "callback://",
            scopes: [.read],
            pkce: pkce,
            state: "state-123"
        )
        let url = try factory.makeURL(locale: Locale(identifier: "en_US"))
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = Dictionary(
            uniqueKeysWithValues: (components?.queryItems ?? []).map { ($0.name, $0.value ?? "") }
        )
        #expect(items["code_challenge"] == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
        #expect(items["code_challenge_method"] == "S256")
        #expect(items["state"] == "state-123")
    }
}

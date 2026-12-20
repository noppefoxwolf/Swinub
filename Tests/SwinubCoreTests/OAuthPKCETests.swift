import Foundation
import HTTPTypes
import Testing

@testable import SwinubCore

@Suite("OAuthPKCETests")
struct OAuthPKCETests {
    @Test func rfc7636AppendixBTestVector() {
        let pkce = OAuthPKCE(codeVerifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        #expect(pkce.codeChallengeMethod == "S256")
        #expect(pkce.codeChallenge == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
    }

    @Test func generateProducesValidUniqueValues() {
        let first = OAuthPKCE.generate()
        let second = OAuthPKCE.generate()

        #expect(first.codeVerifier.count == 43)
        #expect(first.codeChallenge.count == 43)
        #expect(first.codeVerifier != second.codeVerifier)
        #expect(!first.codeVerifier.contains("+"))
        #expect(!first.codeVerifier.contains("/"))
        #expect(!first.codeVerifier.contains("="))
    }

    @Test func generateStateProducesValidUniqueValues() {
        let first = OAuthPKCE.generateState()
        let second = OAuthPKCE.generateState()

        #expect(first.count == 43)
        #expect(first != second)
        #expect(!first.contains("+"))
        #expect(!first.contains("/"))
        #expect(!first.contains("="))
    }

    @Test func postOAuthTokenIncludesCodeVerifierWhenProvided() async throws {
        let request = PostOAuthToken(
            host: "mastodon.social",
            clientID: "cid",
            clientSecret: "csecret",
            redirectURI: "callback://",
            code: "auth-code",
            scopes: [.read],
            codeVerifier: "verifier-123"
        )
        let (_, body) = try await request.makeHTTPRequest()
        let json = try #require(
            try JSONSerialization.jsonObject(with: body) as? [String: String]
        )
        #expect(json["code_verifier"] == "verifier-123")
        #expect(json["code"] == "auth-code")
    }

    @Test func postOAuthTokenOmitsCodeVerifierWhenNil() async throws {
        let request = PostOAuthToken(
            host: "mastodon.social",
            clientID: "cid",
            clientSecret: "csecret",
            redirectURI: "callback://",
            code: "auth-code",
            scopes: [.read]
        )
        let (_, body) = try await request.makeHTTPRequest()
        let json = try #require(
            try JSONSerialization.jsonObject(with: body) as? [String: String]
        )
        #expect(json["code_verifier"] == nil)
    }

    @Test func discoveryMetadataDecodingAndPKCESupport() throws {
        let request = GetWellKnownOAuthAuthorizationServer(host: "mastodon.social")
        #expect(request.path == "/.well-known/oauth-authorization-server")
        #expect(request.method == .get)

        let supportedJSON = Data(
            #"""
            {
                "issuer": "https://mastodon.social/",
                "authorization_endpoint": "https://mastodon.social/oauth/authorize",
                "token_endpoint": "https://mastodon.social/oauth/token",
                "revocation_endpoint": "https://mastodon.social/oauth/revoke",
                "code_challenge_methods_supported": ["S256"]
            }
            """#.utf8
        )
        let supported = try request.decode(supportedJSON)
        #expect(supported.issuer == "https://mastodon.social/")
        #expect(supported.supportsS256PKCE == true)

        let plainOnlyJSON = Data(
            #"""
            {
                "code_challenge_methods_supported": ["plain"]
            }
            """#.utf8
        )
        let plainOnly = try request.decode(plainOnlyJSON)
        #expect(plainOnly.supportsS256PKCE == false)

        let emptyJSON = Data("{}".utf8)
        let empty = try request.decode(emptyJSON)
        #expect(empty.supportsS256PKCE == false)
    }

    @Test func callbackExtractsCodeWithMatchingState() throws {
        let url = try #require(URL(string: "callback://?code=abc123&state=expected-state"))
        let code = try OAuthCallback.extractCode(from: url, expectedState: "expected-state")
        #expect(code == "abc123")
    }

    @Test func callbackRejectsMissingOrMismatchedState() throws {
        let missingStateURL = try #require(URL(string: "callback://?code=abc123"))
        #expect(throws: OAuthCallbackError.missingState) {
            try OAuthCallback.extractCode(from: missingStateURL, expectedState: "expected-state")
        }

        let mismatchURL = try #require(URL(string: "callback://?code=abc123&state=wrong-state"))
        #expect(throws: OAuthCallbackError.stateMismatch) {
            try OAuthCallback.extractCode(from: mismatchURL, expectedState: "expected-state")
        }

        let errorWithWrongStateURL = try #require(
            URL(string: "callback://?error=access_denied&state=wrong-state")
        )
        #expect(throws: OAuthCallbackError.stateMismatch) {
            try OAuthCallback.extractCode(from: errorWithWrongStateURL, expectedState: "expected-state")
        }
    }

    @Test func callbackHandlesAuthorizationErrorAndMissingCode() throws {
        let errorURL = try #require(
            URL(string: "callback://?error=access_denied&error_description=Denied&state=ok")
        )
        #expect(
            throws: OAuthCallbackError.authorizationError(error: "access_denied", description: "Denied")
        ) {
            try OAuthCallback.extractCode(from: errorURL, expectedState: "ok")
        }

        let noCodeURL = try #require(URL(string: "callback://?state=ok"))
        #expect(throws: OAuthCallbackError.missingAuthorizationCode) {
            try OAuthCallback.extractCode(from: noCodeURL, expectedState: "ok")
        }
    }

    @Test func callbackAllowsOmittedExpectedState() throws {
        let url = try #require(URL(string: "callback://?code=legacy-code"))
        let code = try OAuthCallback.extractCode(from: url)
        #expect(code == "legacy-code")
    }
}

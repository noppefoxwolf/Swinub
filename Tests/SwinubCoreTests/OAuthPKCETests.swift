import Foundation
import HTTPTypes
import Testing

@testable import SwinubCore

private struct StubSession: EndpointSession {
    let handler: @Sendable (HTTPRequest) async throws -> (Data, HTTPResponse)

    func response<T: HTTPEndpointRequest>(
        for request: T
    ) async throws -> (response: T.Response, httpResponse: HTTPResponse) {
        let (httpRequest, _) = try await request.makeHTTPRequest()
        let (data, httpResponse) = try await handler(httpRequest)
        if !(200..<300).contains(httpResponse.status.code) {
            throw SwinubError(
                error: MessageError(errorDescription: "HTTP \(httpResponse.status.code)"),
                httpResponse: httpResponse
            )
        }
        return (try request.decode(data), httpResponse)
    }
}

@Suite("OAuthPKCETests")
struct OAuthPKCETests {
    #if canImport(CryptoKit)
    @Test func rfc7636AppendixBTestVector() throws {
        let pkce = try OAuthPKCE(codeVerifier: "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        #expect(pkce.codeChallengeMethod == "S256")
        #expect(pkce.codeChallenge == "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
    }

    @Test func rejectsInvalidCodeVerifier() {
        #expect(throws: OAuthPKCEError.invalidCodeVerifier) {
            try OAuthPKCE(codeVerifier: "too-short")
        }
        #expect(throws: OAuthPKCEError.invalidCodeVerifier) {
            try OAuthPKCE(codeVerifier: String(repeating: "a", count: 129))
        }
        #expect(throws: OAuthPKCEError.invalidCodeVerifier) {
            try OAuthPKCE(codeVerifier: String(repeating: "!", count: 43))
        }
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
    #endif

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

    @Test func discoveryMetadataDecodingAndIssuerValidation() throws {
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
        #expect(supported.matchesHost("mastodon.social") == true)
        #expect(supported.matchesHost("MASTODON.SOCIAL") == true)
        #expect(supported.matchesHost("evil.example") == false)
        #expect(OAuthAuthorizationServerMetadata(
            issuer: "https://mastodon.social?foo=bar",
            authorizationEndpoint: nil,
            tokenEndpoint: nil,
            revocationEndpoint: nil,
            userinfoEndpoint: nil,
            scopesSupported: nil,
            responseTypesSupported: nil,
            grantTypesSupported: nil,
            codeChallengeMethodsSupported: ["S256"]
        ).matchesHost("mastodon.social") == false)
        #expect(OAuthAuthorizationServerMetadata(
            issuer: "https://mastodon.social#frag",
            authorizationEndpoint: nil,
            tokenEndpoint: nil,
            revocationEndpoint: nil,
            userinfoEndpoint: nil,
            scopesSupported: nil,
            responseTypesSupported: nil,
            grantTypesSupported: nil,
            codeChallengeMethodsSupported: ["S256"]
        ).matchesHost("mastodon.social") == false)
        #expect(OAuthAuthorizationServerMetadata(
            issuer: "https://user:pass@mastodon.social/",
            authorizationEndpoint: nil,
            tokenEndpoint: nil,
            revocationEndpoint: nil,
            userinfoEndpoint: nil,
            scopesSupported: nil,
            responseTypesSupported: nil,
            grantTypesSupported: nil,
            codeChallengeMethodsSupported: ["S256"]
        ).matchesHost("mastodon.social") == false)
        #expect(OAuthAuthorizationServerMetadata(
            issuer: "https://mastodon.social:8443",
            authorizationEndpoint: nil,
            tokenEndpoint: nil,
            revocationEndpoint: nil,
            userinfoEndpoint: nil,
            scopesSupported: nil,
            responseTypesSupported: nil,
            grantTypesSupported: nil,
            codeChallengeMethodsSupported: ["S256"]
        ).matchesHost("mastodon.social") == false)

        let plainOnlyJSON = Data(
            #"""
            {
                "issuer": "https://mastodon.social",
                "code_challenge_methods_supported": ["plain"]
            }
            """#.utf8
        )
        let plainOnly = try request.decode(plainOnlyJSON)
        #expect(plainOnly.supportsS256PKCE == false)
        #expect(plainOnly.matchesHost("mastodon.social") == true)

        let emptyJSON = Data("{}".utf8)
        let empty = try request.decode(emptyJSON)
        #expect(empty.supportsS256PKCE == false)
        #expect(empty.matchesHost("mastodon.social") == false)
    }

    @Test func supportsS256PKCEFallbackAndErrorPropagation() async throws {
        let supportedSession = StubSession { _ in
            (
                Data(#"{"issuer":"https://mastodon.social","code_challenge_methods_supported":["S256"]}"#.utf8),
                HTTPResponse(status: .ok)
            )
        }
        #expect(try await supportedSession.supportsS256PKCE(host: "mastodon.social") == true)

        let notFoundSession = StubSession { _ in
            (Data(), HTTPResponse(status: .notFound))
        }
        #expect(try await notFoundSession.supportsS256PKCE(host: "mastodon.social") == false)

        let goneSession = StubSession { _ in
            (Data(), HTTPResponse(status: .gone))
        }
        #expect(try await goneSession.supportsS256PKCE(host: "mastodon.social") == false)

        let htmlFallbackSession = StubSession { _ in
            (Data("<html><body>Not found</body></html>".utf8), HTTPResponse(status: .ok))
        }
        #expect(try await htmlFallbackSession.supportsS256PKCE(host: "mastodon.social") == false)

        let serverErrorSession = StubSession { _ in
            (Data(), HTTPResponse(status: .internalServerError))
        }
        await #expect(throws: SwinubError.self) {
            try await serverErrorSession.supportsS256PKCE(host: "mastodon.social")
        }

        let cancelledSession = StubSession { _ in
            throw CancellationError()
        }
        await #expect(throws: CancellationError.self) {
            try await cancelledSession.supportsS256PKCE(host: "mastodon.social")
        }

        let mismatchedIssuerSession = StubSession { _ in
            (
                Data(#"{"issuer":"https://evil.example","code_challenge_methods_supported":["S256"]}"#.utf8),
                HTTPResponse(status: .ok)
            )
        }
        await #expect(throws: MessageError.self) {
            try await mismatchedIssuerSession.supportsS256PKCE(host: "mastodon.social")
        }
    }

    @Test func callbackExtractsCodeWithMatchingState() throws {
        let url = try #require(URL(string: "callback://?code=abc123&state=expected-state"))
        let code = try OAuthCallback.extractCode(from: url, expectedState: "expected-state")
        #expect(code == "abc123")
    }

    @Test func callbackRejectsMissingMismatchedAndEmptyState() throws {
        let missingStateURL = try #require(URL(string: "callback://?code=abc123"))
        #expect(throws: OAuthCallbackError.missingState) {
            try OAuthCallback.extractCode(from: missingStateURL, expectedState: "expected-state")
        }

        let mismatchURL = try #require(URL(string: "callback://?code=abc123&state=wrong-state"))
        #expect(throws: OAuthCallbackError.stateMismatch) {
            try OAuthCallback.extractCode(from: mismatchURL, expectedState: "expected-state")
        }

        let emptyExpectedURL = try #require(URL(string: "callback://?code=abc123&state="))
        #expect(throws: OAuthCallbackError.invalidExpectedState) {
            try OAuthCallback.extractCode(from: emptyExpectedURL, expectedState: "")
        }

        let errorWithWrongStateURL = try #require(
            URL(string: "callback://?error=access_denied&state=wrong-state")
        )
        #expect(throws: OAuthCallbackError.stateMismatch) {
            try OAuthCallback.extractCode(from: errorWithWrongStateURL, expectedState: "expected-state")
        }
    }

    @Test func callbackRejectsDuplicateQueryParameters() throws {
        let dupState = try #require(URL(string: "callback://?code=abc&state=ok&state=evil"))
        #expect(throws: OAuthCallbackError.duplicateParameter("state")) {
            try OAuthCallback.extractCode(from: dupState, expectedState: "ok")
        }

        let dupCode = try #require(URL(string: "callback://?code=a&code=b&state=ok"))
        #expect(throws: OAuthCallbackError.duplicateParameter("code")) {
            try OAuthCallback.extractCode(from: dupCode, expectedState: "ok")
        }

        let dupError = try #require(URL(string: "callback://?error=a&error=b&state=ok"))
        #expect(throws: OAuthCallbackError.duplicateParameter("error")) {
            try OAuthCallback.extractCode(from: dupError, expectedState: "ok")
        }
    }

    @Test func callbackHandlesAuthorizationErrorEmptyErrorAndMissingCode() throws {
        let errorURL = try #require(
            URL(string: "callback://?error=access_denied&error_description=Denied&state=ok")
        )
        #expect(
            throws: OAuthCallbackError.authorizationError(error: "access_denied", description: "Denied")
        ) {
            try OAuthCallback.extractCode(from: errorURL, expectedState: "ok")
        }

        let emptyErrorURL = try #require(URL(string: "callback://?error=&code=valid&state=ok"))
        let validCode = try OAuthCallback.extractCode(from: emptyErrorURL, expectedState: "ok")
        #expect(validCode == "valid")

        let noCodeURL = try #require(URL(string: "callback://?state=ok"))
        #expect(throws: OAuthCallbackError.missingAuthorizationCode) {
            try OAuthCallback.extractCode(from: noCodeURL, expectedState: "ok")
        }

        let emptyCodeURL = try #require(URL(string: "callback://?code=&state=ok"))
        #expect(throws: OAuthCallbackError.missingAuthorizationCode) {
            try OAuthCallback.extractCode(from: emptyCodeURL, expectedState: "ok")
        }
    }

    @Test func callbackAllowsOmittedExpectedState() throws {
        let url = try #require(URL(string: "callback://?code=legacy-code"))
        let code = try OAuthCallback.extractCode(from: url)
        #expect(code == "legacy-code")
    }
}

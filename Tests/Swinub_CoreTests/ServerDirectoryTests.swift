import Foundation
import Swinub_Core
import Testing

@Suite
struct ServerDirectoryTests {
    @Test
    func decodeServers() throws {
        let json = """
        [
          {
            "domain": "mastodon.social",
            "version": "5.0.0",
            "description": "The original server of Mastodon.",
            "languages": ["en"],
            "region": "",
            "categories": ["general"],
            "proxied_thumbnail": "https://proxy.joinmastodon.org/example.png",
            "blurhash": "UeKUpFxuo~R%0nW;WCnhF6RjaJt757oJodS$",
            "total_users": 921100,
            "last_week_users": 272530,
            "approval_required": false,
            "language_override": null,
            "legal_body_type": null,
            "language": "en",
            "category": "general"
          },
          {
            "domain": "mstdn.jp",
            "version": "4.7.6",
            "description": "Mastodon日本鯖です。",
            "languages": ["en"],
            "region": "asia",
            "categories": ["general"],
            "proxied_thumbnail": "https://proxy.joinmastodon.org/mstdn.png",
            "blurhash": null,
            "total_users": 305939,
            "last_week_users": 10305,
            "approval_required": true,
            "language_override": ["ja"],
            "legal_body_type": "juridicial",
            "language": "ja",
            "category": "general"
          }
        ]
        """
        let request = GetServerDirectoryServers()
        let servers = try request.decode(Data(json.utf8))
        #expect(servers.count == 2)
        #expect(servers[0].domain == "mastodon.social")
        #expect(servers[0].approvalRequired == false)
        #expect(servers[0].languageOverride == nil)
        #expect(servers[0].legalBodyType == nil)
        #expect(servers[1].domain == "mstdn.jp")
        #expect(servers[1].blurhash == nil)
        #expect(servers[1].languageOverride == ["ja"])
        #expect(servers[1].legalBodyType == "juridicial")
    }

    @Test
    func serversRequestQueryItems() async throws {
        let request = GetServerDirectoryServers(
            language: "ja",
            category: "general",
            region: "asia",
            ownership: "private",
            registrations: "instant"
        )
        let (httpRequest, _) = try await request.makeHTTPRequest()
        #expect(httpRequest.method == .get)
        #expect(httpRequest.authority == "api.joinmastodon.org")
        #expect(
            httpRequest.path
                == "/servers?language=ja&category=general&region=asia&ownership=private&registrations=instant"
        )
    }

    @Test
    func decodeCategories() throws {
        let json = """
        [
          {"category": "general", "servers_count": 98},
          {"category": "tech", "servers_count": 40}
        ]
        """
        let request = GetServerDirectoryCategories()
        let categories = try request.decode(Data(json.utf8))
        #expect(categories.count == 2)
        #expect(categories[0].category == "general")
        #expect(categories[0].serversCount == 98)
    }

    @Test
    func decodeLanguages() throws {
        let json = """
        [
          {"locale": "ja", "language": "日本語", "servers_count": 3},
          {"locale": "be", "language": null, "servers_count": 1}
        ]
        """
        let request = GetServerDirectoryLanguages()
        let languages = try request.decode(Data(json.utf8))
        #expect(languages.count == 2)
        #expect(languages[0].locale == "ja")
        #expect(languages[0].language == "日本語")
        #expect(languages[0].serversCount == 3)
        #expect(languages[1].locale == "be")
        #expect(languages[1].language == nil)
    }

    @Test
    func decodeStatistics() throws {
        let json = """
        [
          {
            "period": "2026-11-04",
            "server_count": "7239",
            "user_count": "10499015",
            "active_user_count": "743213"
          }
        ]
        """
        let request = GetServerDirectoryStatistics()
        let statistics = try request.decode(Data(json.utf8))
        #expect(statistics.count == 1)
        #expect(statistics[0].period == "2026-11-04")
        #expect(statistics[0].serverCount == "7239")
        #expect(statistics[0].userCount == "10499015")
        #expect(statistics[0].activeUserCount == "743213")
    }
}

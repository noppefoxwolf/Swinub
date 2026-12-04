import ArgumentParser
import Foundation
import Swinub

struct ServerDirectory: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "server-directory",
        abstract: "Fetch directory data from api.joinmastodon.org.",
        subcommands: [Servers.self, Categories.self, Languages.self, Statistics.self]
    )

    struct Servers: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "servers",
            abstract: "List servers from api.joinmastodon.org."
        )

        @Option(help: "API host, defaults to api.joinmastodon.org.")
        var host = "api.joinmastodon.org"

        @Option(help: "Filter by language code, for example en or ja.")
        var language: String?

        @Option(help: "Filter by category, for example general or tech.")
        var category: String?

        @Option(help: "Filter by region, for example europe or asia.")
        var region: String?

        @Option(help: "Filter by ownership.")
        var ownership: String?

        @Option(help: "Filter by registrations status.")
        var registrations: String?

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let request = GetServerDirectoryServers(
                host: host,
                language: language,
                category: category,
                region: region,
                ownership: ownership,
                registrations: registrations
            )
            let (servers, _) = try await SwinubDefaults.session.response(for: request)
            if json {
                try printJSON(servers)
            } else {
                for server in servers {
                    print(
                        "\(server.domain)\t\(server.category)\t\(server.language)\tusers:\(server.totalUsers)\tactive:\(server.lastWeekUsers)\tapproval:\(server.approvalRequired)"
                    )
                }
            }
        }
    }

    struct Categories: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "categories",
            abstract: "List server categories from api.joinmastodon.org."
        )

        @Option(help: "API host, defaults to api.joinmastodon.org.")
        var host = "api.joinmastodon.org"

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let request = GetServerDirectoryCategories(host: host)
            let (categories, _) = try await SwinubDefaults.session.response(for: request)
            if json {
                try printJSON(categories)
            } else {
                for category in categories {
                    print("\(category.category)\t\(category.serversCount)")
                }
            }
        }
    }

    struct Languages: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "languages",
            abstract: "List server languages from api.joinmastodon.org."
        )

        @Option(help: "API host, defaults to api.joinmastodon.org.")
        var host = "api.joinmastodon.org"

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let request = GetServerDirectoryLanguages(host: host)
            let (languages, _) = try await SwinubDefaults.session.response(for: request)
            if json {
                try printJSON(languages)
            } else {
                for language in languages {
                    let name = language.language ?? "-"
                    print("\(language.locale)\t\(name)\t\(language.serversCount)")
                }
            }
        }
    }

    struct Statistics: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "statistics",
            abstract: "Fetch network statistics from api.joinmastodon.org."
        )

        @Option(help: "API host, defaults to api.joinmastodon.org.")
        var host = "api.joinmastodon.org"

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let request = GetServerDirectoryStatistics(host: host)
            let (statistics, _) = try await SwinubDefaults.session.response(for: request)
            if json {
                try printJSON(statistics)
            } else {
                for statistic in statistics {
                    print(
                        "\(statistic.period)\tservers:\(statistic.serverCount)\tusers:\(statistic.userCount)\tactive:\(statistic.activeUserCount)"
                    )
                }
            }
        }
    }

    private static func printJSON<T: Encodable>(_ value: T) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.keyEncodingStrategy = .convertToSnakeCase
        let data = try encoder.encode(value)
        guard let json = String(data: data, encoding: .utf8) else {
            throw ValidationError("Failed to encode response as JSON.")
        }
        print(json)
    }
}

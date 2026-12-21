import ArgumentParser
import Foundation
import Swinub

struct Lists: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "lists",
        abstract: "Manage Mastodon lists.",
        subcommands: [
            ListAll.self,
            Get.self,
            Create.self,
            Update.self,
            Delete.self,
            Accounts.self,
            AddAccounts.self,
            RemoveAccounts.self,
            ForAccount.self,
        ],
        defaultSubcommand: ListAll.self
    )

    struct ListAll: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "list",
            abstract: "Fetch all lists you own."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let lists = try await SwinubDefaults.session.response(
                for: GetV1Lists(authorization: authorization)
            ).response

            if json {
                try printListJSON(lists)
            } else {
                for list in lists {
                    printListText(list)
                }
            }
        }
    }

    struct Get: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "get",
            abstract: "Fetch a single list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let list = try await SwinubDefaults.session.response(
                for: GetV1List(
                    id: Swinub.List.ID(rawValue: id),
                    authorization: authorization
                )
            ).response

            if json {
                try printListJSON(list)
            } else {
                printListText(list)
            }
        }
    }

    struct Create: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "create",
            abstract: "Create a new list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "The title of the list.")
        var title: String

        @Option(help: "Replies policy (followed, list, or none).")
        var repliesPolicy: String?

        @Option(help: "Whether members of this list should be hidden from the home timeline (true or false).")
        var exclusive: Bool?

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let parsedRepliesPolicy = try parseRepliesPolicy(repliesPolicy)
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let list = try await SwinubDefaults.session.response(
                for: PostV1List(
                    title: title,
                    repliesPolicy: parsedRepliesPolicy,
                    exclusive: exclusive,
                    authorization: authorization
                )
            ).response

            if json {
                try printListJSON(list)
            } else {
                printListText(list)
            }
        }
    }

    struct Update: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "update",
            abstract: "Update an existing list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        @Option(help: "The new title of the list.")
        var title: String

        @Option(help: "Replies policy (followed, list, or none).")
        var repliesPolicy: String?

        @Option(help: "Whether members of this list should be hidden from the home timeline (true or false).")
        var exclusive: Bool?

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let parsedRepliesPolicy = try parseRepliesPolicy(repliesPolicy)
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let list = try await SwinubDefaults.session.response(
                for: PutV1List(
                    id: Swinub.List.ID(rawValue: id),
                    title: title,
                    repliesPolicy: parsedRepliesPolicy,
                    exclusive: exclusive,
                    authorization: authorization
                )
            ).response

            if json {
                try printListJSON(list)
            } else {
                printListText(list)
            }
        }
    }

    struct Delete: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "delete",
            abstract: "Delete a list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        mutating func run() async throws {
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            _ = try await SwinubDefaults.session.response(
                for: DeleteV1List(
                    id: Swinub.List.ID(rawValue: id),
                    authorization: authorization
                )
            )
            print("Deleted list \(id).")
        }
    }

    struct Accounts: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "accounts",
            abstract: "View accounts in a list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        @Option(help: "Maximum number of accounts to fetch (0 for all).")
        var limit: Int?

        @Option(help: "Fetch accounts older than this ID.")
        var maxID: String?

        @Option(help: "Fetch accounts newer than this ID.")
        var minID: String?

        @Option(help: "Fetch accounts newer than this ID (since_id).")
        var sinceID: String?

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let accounts = try await SwinubDefaults.session.response(
                for: GetV1ListsAccounts(
                    id: .init(rawValue: id),
                    maxID: maxID.map(Account.ID.init(rawValue:)),
                    sinceID: sinceID.map(Account.ID.init(rawValue:)),
                    minID: minID.map(Account.ID.init(rawValue:)),
                    limit: limit,
                    authorization: authorization
                )
            ).response

            if json {
                try printListJSON(accounts)
            } else {
                for account in accounts {
                    print("[\(account.id.rawValue)] @\(account.acct) (\(account.displayName))")
                }
            }
        }
    }

    struct AddAccounts: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "add-accounts",
            abstract: "Add accounts to a list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        @Option(name: .customLong("account-id"), help: "Account ID to add. May be specified multiple times.")
        var accountIDs: [String] = []

        mutating func run() async throws {
            guard !accountIDs.isEmpty else {
                throw ValidationError("At least one --account-id is required.")
            }
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            _ = try await SwinubDefaults.session.response(
                for: PostV1ListsAccounts(
                    listID: Swinub.List.ID(rawValue: id),
                    accountIDs: accountIDs.map(Account.ID.init(rawValue:)),
                    authorization: authorization
                )
            )
            print("Added \(accountIDs.count) account(s) to list \(id).")
        }
    }

    struct RemoveAccounts: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "remove-accounts",
            abstract: "Remove accounts from a list."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "List ID.")
        var id: String

        @Option(name: .customLong("account-id"), help: "Account ID to remove. May be specified multiple times.")
        var accountIDs: [String] = []

        mutating func run() async throws {
            guard !accountIDs.isEmpty else {
                throw ValidationError("At least one --account-id is required.")
            }
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            _ = try await SwinubDefaults.session.response(
                for: DeleteV1ListsAccounts(
                    listID: Swinub.List.ID(rawValue: id),
                    accountIDs: accountIDs.map(Account.ID.init(rawValue:)),
                    authorization: authorization
                )
            )
            print("Removed \(accountIDs.count) account(s) from list \(id).")
        }
    }

    struct ForAccount: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "for-account",
            abstract: "Fetch lists containing a specific account."
        )

        @Option(help: "Instance host, for example mastodon.social. Defaults to the active account's host.")
        var host: String?

        @Option(help: "OAuth access token. Defaults to SWINUB_ACCESS_TOKEN or the active Keychain account.")
        var accessToken: String?

        @Option(help: "Account ID.")
        var accountID: String

        @Flag(help: "Print raw JSON.")
        var json = false

        mutating func run() async throws {
            let authorization = try await AuthStore().resolveAuthorization(
                host: host,
                accessToken: accessToken
            )
            let lists = try await SwinubDefaults.session.response(
                for: GetV1AccountsLists(
                    id: Account.ID(rawValue: accountID),
                    authorization: authorization
                )
            ).response

            if json {
                try printListJSON(lists)
            } else {
                for list in lists {
                    printListText(list)
                }
            }
        }
    }
}

private func parseRepliesPolicy(_ value: String?) throws -> Swinub.List.RepliesPolicy? {
    guard let value else { return nil }
    guard let policy = Swinub.List.RepliesPolicy(rawValue: value) else {
        throw ValidationError("Invalid replies policy: \(value). Expected one of: followed, list, none.")
    }
    return policy
}

private func printListJSON<T: Encodable>(_ value: T) throws {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    encoder.keyEncodingStrategy = .convertToSnakeCase
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(value)
    guard let json = String(data: data, encoding: .utf8) else {
        throw ValidationError("Failed to encode response as JSON.")
    }
    print(json)
}

private func printListText(_ list: Swinub.List) {
    var details: [String] = []
    if let repliesPolicy = list.repliesPolicy {
        details.append("replies_policy=\(repliesPolicy)")
    }
    if let exclusive = list.exclusive {
        details.append("exclusive=\(exclusive)")
    }
    if details.isEmpty {
        print("[\(list.id.rawValue)] \(list.title)")
    } else {
        print("[\(list.id.rawValue)] \(list.title) (\(details.joined(separator: ", ")))")
    }
}

@testable import SwinubCore
import Foundation
import HTTPTypes
import Testing

@Suite
struct MissingEndpointsGroup3Tests {
    private var authorization: Authorization {
        Authorization(
            host: "example.com",
            accountID: .init(rawValue: "account-1"),
            oauthToken: "token"
        )
    }

    @Test
    func instanceRequests() throws {
        #expect(GetV1InstanceActivity(host: "example.com").path == "/api/v1/instance/activity")
        #expect(GetV1InstanceRules(host: "example.com").path == "/api/v1/instance/rules")
        #expect(GetV1InstanceDomainBlocks(host: "example.com").path == "/api/v1/instance/domain_blocks")
        #expect(
            GetV1InstanceExtendedDescription(host: "example.com").path
                == "/api/v1/instance/extended_description"
        )
        #expect(
            GetV1InstanceTranslationLanguages(host: "example.com").path
                == "/api/v1/instance/translation_languages"
        )
        #expect(
            GetV1InstanceTermsOfService(host: "example.com").path
                == "/api/v1/instance/terms_of_service"
        )
        #expect(
            GetV1InstanceTermsOfService(host: "example.com", date: "2025-04-15").path
                == "/api/v1/instance/terms_of_service/2025-04-15"
        )

        let activity = try GetV1InstanceActivity(host: "example.com").decode(
            Data(#"[{"week":"1574640000","statuses":"37125","logins":"14239","registrations":"542"}]"#.utf8)
        )
        #expect(activity.first?.statuses == "37125")

        let blocks = try GetV1InstanceDomainBlocks(host: "example.com").decode(
            Data(#"[{"domain":"example.org","digest":"abc","severity":"suspend","comment":null}]"#.utf8)
        )
        #expect(blocks.first?.severity == .suspend)

        let languages = try GetV1InstanceTranslationLanguages(host: "example.com").decode(
            Data(#"{"en":["de","es"]}"#.utf8)
        )
        #expect(languages["en"] == ["de", "es"])

        let terms = try GetV1InstanceTermsOfService(host: "example.com").decode(
            Data(#"{"effective_date":"2025-04-15","effective":true,"content":"<p>x</p>","succeeded_by":null}"#.utf8)
        )
        #expect(terms.effective)
    }

    @Test
    func statusHistoryAndQuotesRequests() throws {
        let history = GetV1StatusesHistory(id: .init(rawValue: "1"), host: "example.com")
        #expect(history.method == .get)
        #expect(history.path == "/api/v1/statuses/1/history")

        var quotes = GetV1StatusesQuotes(id: .init(rawValue: "1"), authorization: authorization)
        quotes.limit = 20
        #expect(quotes.path == "/api/v1/statuses/1/quotes")
        #expect(quotes.queryItems == [URLQueryItem(name: "limit", value: "20")])
    }

    @Test
    func notificationRequests() throws {
        var unread = GetV1NotificationsUnreadCount(authorization: authorization)
        unread.limit = 100
        unread.types = ["mention"]
        #expect(unread.path == "/api/v1/notifications/unread_count")
        #expect(
            unread.queryItems == [
                URLQueryItem(name: "limit", value: "100"),
                URLQueryItem(name: "types[]", value: "mention"),
            ]
        )
        #expect(try unread.decode(Data(#"{"count":42}"#.utf8)).count == 42)

        #expect(GetV2NotificationsPolicy(authorization: authorization).path == "/api/v2/notifications/policy")

        var patch = PatchV2NotificationsPolicy(authorization: authorization)
        patch.forPrivateMentions = .drop
        #expect(patch.method == .patch)
        #expect(patch.path == "/api/v2/notifications/policy")

        let policy = try GetV2NotificationsPolicy(authorization: authorization).decode(
            Data(
                #"{"for_not_following":"accept","for_not_followers":"accept","for_new_accounts":"filter","for_private_mentions":"drop","for_limited_accounts":"filter","summary":{"pending_requests_count":1,"pending_notifications_count":2}}"#
                    .utf8
            )
        )
        #expect(policy.forPrivateMentions == .drop)
        #expect(policy.summary.pendingNotificationsCount == 2)

        var grouped = GetV2Notifications(authorization: authorization)
        grouped.limit = 2
        grouped.groupedTypes = ["favourite"]
        #expect(grouped.path == "/api/v2/notifications")
        #expect(
            grouped.queryItems == [
                URLQueryItem(name: "limit", value: "2"),
                URLQueryItem(name: "grouped_types[]", value: "favourite"),
            ]
        )

        let results = try grouped.decode(
            Data(
                #"{"accounts":[],"statuses":[],"notification_groups":[{"group_key":"favourite-1-2","notifications_count":2,"type":"favourite","most_recent_notification_id":"196014","page_min_id":"196013","page_max_id":"196014","latest_page_notification_at":"2024-08-23T08:59:56.743Z","sample_account_ids":["16"],"status_id":"1"}]}"#
                    .utf8
            )
        )
        #expect(results.notificationGroups.first?.notificationsCount == 2)
        #expect(results.notificationGroups.first?.type == .favourite)

        #expect(
            GetV2NotificationsGroup(groupKey: "k", authorization: authorization).path
                == "/api/v2/notifications/k"
        )
        let dismiss = PostV2NotificationsGroupDismiss(groupKey: "k", authorization: authorization)
        #expect(dismiss.method == .post)
        #expect(dismiss.path == "/api/v2/notifications/k/dismiss")
        #expect(
            GetV2NotificationsGroupAccounts(groupKey: "k", authorization: authorization).path
                == "/api/v2/notifications/k/accounts"
        )
        #expect(
            GetV2NotificationsUnreadCount(authorization: authorization).path
                == "/api/v2/notifications/unread_count"
        )
    }

    @Test
    func filterRequests() throws {
        #expect(
            GetV2FiltersKeywords(authorization: authorization, filterID: "1").path
                == "/api/v2/filters/1/keywords"
        )
        #expect(
            GetV2FiltersKeyword(authorization: authorization, keywordID: .init(rawValue: "2")).path
                == "/api/v2/filters/keywords/2"
        )
        let put = PutV2FiltersKeywords(
            authorization: authorization,
            keywordID: .init(rawValue: "2"),
            keywordsAttribute: KeywordsAttribute(keyword: "other", wholeWord: false)
        )
        #expect(put.method == .put)
        #expect(put.path == "/api/v2/filters/keywords/2")

        #expect(
            GetV2FiltersStatuses(authorization: authorization, filterID: "1").path
                == "/api/v2/filters/1/statuses"
        )
        let post = PostV2FiltersStatuses(
            authorization: authorization,
            filterID: "1",
            statusID: .init(rawValue: "3")
        )
        #expect(post.method == .post)
        #expect(post.path == "/api/v2/filters/1/statuses")
        let decoded = try post.decode(Data(#"{"id":"897","status_id":"3"}"#.utf8))
        #expect(decoded.statusId.rawValue == "3")

        #expect(
            GetV2FiltersStatus(authorization: authorization, filterStatusID: .init(rawValue: "897")).path
                == "/api/v2/filters/statuses/897"
        )
        let delete = DeleteV2FiltersStatuses(
            authorization: authorization,
            filterStatusID: .init(rawValue: "897")
        )
        #expect(delete.method == .delete)
        #expect(delete.path == "/api/v2/filters/statuses/897")
    }

    @Test
    func featuredTagsRequest() {
        let get = GetV1FeaturedTags(authorization: authorization)
        #expect(get.method == .get)
        #expect(get.path == "/api/v1/featured_tags")
    }
}

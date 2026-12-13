// https://github.com/fedibird/mastodon/blob/main/app/serializers/rest/instance_serializer.rb#L107
/// A Fedibird instance capability. Compatible servers can return
/// additional values, so unknown capabilities decode instead of failing.
public struct FedibirdCapability: RawRepresentable, Codable, Equatable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let favouriteHashtag = Self(rawValue: "favourite_hashtag")
    public static let favouriteDomain = Self(rawValue: "favourite_domain")
    public static let favouriteList = Self(rawValue: "favourite_list")
    public static let statusExpire = Self(rawValue: "status_expire")
    public static let followNoDelivery = Self(rawValue: "follow_no_delivery")
    public static let followHashtag = Self(rawValue: "follow_hashtag")
    public static let subscribeAccount = Self(rawValue: "subscribe_account")
    public static let subscribeDomain = Self(rawValue: "subscribe_domain")
    public static let subscribeKeyword = Self(rawValue: "subscribe_keyword")
    public static let timelineHomeVisibility = Self(rawValue: "timeline_home_visibility")
    public static let timelineNoLocal = Self(rawValue: "timeline_no_local")
    public static let timelineDomain = Self(rawValue: "timeline_domain")
    public static let timelineGroup = Self(rawValue: "timeline_group")
    public static let timelineGroupDirectory = Self(rawValue: "timeline_group_directory")
    public static let visibilityMutual = Self(rawValue: "visibility_mutual")
    public static let visibilityLimited = Self(rawValue: "visibility_limited")
    public static let visibilityPersonal = Self(rawValue: "visibility_personal")
    public static let emojiReaction = Self(rawValue: "emoji_reaction")
    public static let misskeyBirthday = Self(rawValue: "misskey_birthday")
    public static let misskeyLocation = Self(rawValue: "misskey_location")
    public static let statusReference = Self(rawValue: "status_reference")
    public static let searchability = Self(rawValue: "searchability")
    public static let statusCompactMode = Self(rawValue: "status_compact_mode")
    public static let accountConversations = Self(rawValue: "account_conversations")
    public static let enableWideEmoji = Self(rawValue: "enable_wide_emoji")
    public static let enableWideEmojiReaction = Self(rawValue: "enable_wide_emoji_reaction")
    public static let timelineBookmarkMediaOption = Self(rawValue: "timeline_bookmark_media_option")
    public static let timelineFavouriteMediaOption = Self(rawValue: "timeline_favourite_media_option")
    public static let timelineEmojiReactionMediaOption = Self(rawValue: "timeline_emoji_reaction_media_option")
    public static let timelinePersonalMediaOption = Self(rawValue: "timeline_personal_media_option")
    public static let bulkGetApiForAccounts = Self(rawValue: "bulk_get_api_for_accounts")
    public static let bulkGetApiForStatuses = Self(rawValue: "bulk_get_api_for_statuses")
    public static let sortedCustomEmojis = Self(rawValue: "sorted_custom_emojis")
    public static let orderedMediaAttachment = Self(rawValue: "ordered_media_attachment")
    public static let followedMessage = Self(rawValue: "followed_message")
    public static let fullTextSearch = Self(rawValue: "full_text_search")
    // kmyblue extensions
    // https://github.com/kmycode/mastodon/blob/1900a9073b3c40d96fc44fdaf99abc47bfefd7dd/app/helpers/kmyblue_capabilities_helper.rb#L31
    public static let kmyblueSearchability = Self(rawValue: "kmyblue_searchability")
    public static let kmyblueMarkdown = Self(rawValue: "kmyblue_markdown")
    public static let kmyblueReactionDeck = Self(rawValue: "kmyblue_reaction_deck")
    public static let kmyblueVisibilityLogin = Self(rawValue: "kmyblue_visibility_login")
    public static let kmyblueLimitedScope = Self(rawValue: "kmyblue_limited_scope")
    public static let kmyblueAntenna = Self(rawValue: "kmyblue_antenna")
    public static let kmyblueBookmarkCategory = Self(rawValue: "kmyblue_bookmark_category")
    // kmyblue extensions
    // https://github.com/kmycode/mastodon/blob/1900a9073b3c40d96fc44fdaf99abc47bfefd7dd/app/helpers/kmyblue_capabilities_helper.rb#L31
    public static let kmyblueSearchabilityLimited = Self(rawValue: "kmyblue_searchability_limited")
    public static let kmyblueCircleHistory = Self(rawValue: "kmyblue_circle_history")
    public static let kmyblueListNotification = Self(rawValue: "kmyblue_list_notification")
    public static let kmyblueServerFeatures = Self(rawValue: "kmyblue_server_features")
    public static let kmyblueFavouriteAntenna = Self(rawValue: "kmyblue_favourite_antenna")
    public static let kmyblueVisibilityPublicUnlisted = Self(rawValue: "kmyblue_visibility_public_unlisted")
    // kmyblue extensions
    // https://github.com/kmycode/mastodon/blob/1900a9073b3c40d96fc44fdaf99abc47bfefd7dd/app/helpers/kmyblue_capabilities_helper.rb#L31
    public static let kmyblueSearchabilityPublicUnlisted = Self(rawValue: "kmyblue_searchability_public_unlisted")
    public static let kmyblueNoPublicVisibility = Self(rawValue: "kmyblue_no_public_visibility")
}

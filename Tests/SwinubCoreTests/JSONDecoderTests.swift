import Foundation
import Testing

@testable import SwinubCore

@Suite
struct JSONDecoderTests {
    @Test func lenientURLDecode() throws {
        // Entities opt into lenient URL decoding explicitly; a value that is
        // not a valid URL decodes as nil instead of failing the whole entity.
        let json = """
            {
                "name": "swift",
                "url": 123,
                "history": [],
                "following": null
            }
            """
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let tag = try decoder.decode(SwinubCore.Tag.self, from: Data(json.utf8))
        #expect(tag.url == nil)
    }

    @Test func lenientEmojiReactionDecode() throws {
        // A compatible server reusing the key with a different shape decodes
        // as nil through the internal helper entities call explicitly.
        struct Object: Decodable {
            let emojiReactions: [EmojiReaction]?

            enum CodingKeys: CodingKey {
                case emojiReactions
            }

            init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                self.emojiReactions = try container.decodeLenientEmojiReactionsIfPresent(
                    forKey: .emojiReactions
                )
            }
        }
        let json = """
            {
                "emojiReactions": [
                    {
                        "illigalKey" : "!!!"
                    },
                    {
                        "name" : "name",
                        "count" : 0,
                        "accountIds" : ["id"],
                        "me" : true
                    }
                ]
            }
            """
        let object = try JSONDecoder().decode(Object.self, from: Data(json.utf8))
        #expect(object.emojiReactions == nil)
    }

    @Test func dateDecodeWithAndWithoutFractionalSeconds() throws {
        struct Object: Decodable {
            let createdAt: Date
        }
        for strategy in [
            JSONDecoder.DateDecodingStrategy.iso8601WithOptionalFractionalSeconds,
            .millisecondsISO8601,
        ] {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            decoder.dateDecodingStrategy = strategy

            let fractional = try decoder.decode(
                Object.self,
                from: Data(#"{"created_at":"2026-12-13T11:17:11.123Z"}"#.utf8)
            )
            let plain = try decoder.decode(
                Object.self,
                from: Data(#"{"created_at":"2026-12-13T11:17:11Z"}"#.utf8)
            )
            #expect(abs(fractional.createdAt.timeIntervalSince(plain.createdAt) - 0.123) < 0.001)
        }
    }
}

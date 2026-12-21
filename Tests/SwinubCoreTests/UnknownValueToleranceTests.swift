import Foundation
import SwinubCore
import Testing

@Suite
struct UnknownValueToleranceTests {
    @Test func streamKindDecodesUnknownValue() throws {
        let decoded = try JSONDecoder().decode(
            [StreamingKind].self,
            from: Data(#"["user","future:stream"]"#.utf8)
        )
        #expect(decoded == [.user, StreamingKind(rawValue: "future:stream")])
        let encoded = try JSONEncoder().encode(decoded)
        #expect(String(decoding: encoded, as: UTF8.self) == #"["user","future:stream"]"#)
    }

    @Test func fedibirdCapabilityDecodesUnknownValue() throws {
        let decoded = try JSONDecoder().decode(
            [FedibirdCapability].self,
            from: Data(#"["emoji_reaction","future_capability"]"#.utf8)
        )
        #expect(
            decoded == [.emojiReaction, FedibirdCapability(rawValue: "future_capability")]
        )
        let encoded = try JSONEncoder().encode(decoded)
        #expect(
            String(decoding: encoded, as: UTF8.self)
                == #"["emoji_reaction","future_capability"]"#
        )
    }

    @Test func quoteStateDecodesUnknownValue() throws {
        let decoded = try JSONDecoder().decode(
            QuoteState.self,
            from: Data(#""future_state""#.utf8)
        )
        #expect(decoded == QuoteState(rawValue: "future_state"))
        #expect(QuoteState.allCases.contains(.accepted))
    }

    @Test func mastodonIDDecodesStringAndNumber() throws {
        let fromString = try JSONDecoder().decode(
            Account.ID.self,
            from: Data(#""123""#.utf8)
        )
        let fromNumber = try JSONDecoder().decode(
            List.ID.self,
            from: Data("456".utf8)
        )
        #expect(fromString == Account.ID(rawValue: "123"))
        #expect(fromString.description == "123")
        #expect(fromNumber == List.ID(rawValue: "456"))
        let encoded = try JSONEncoder().encode(fromString)
        #expect(String(decoding: encoded, as: UTF8.self) == #""123""#)
    }
}

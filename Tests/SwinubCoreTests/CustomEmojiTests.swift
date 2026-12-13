import Foundation
import SwinubCore
import Testing

@Suite
struct CustomEmojiTests {
    @Test func fedibirdJSON() async throws {
        // Kept as [String]? because a missing aliases key does not map to [String].
        let json = """
            {
              "shortcode": "shortcode",
              "visible_in_picker": true
            }
            """
        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        _ = try decoder.decode(SwinubCore.CustomEmoji.self, from: data)
    }
}

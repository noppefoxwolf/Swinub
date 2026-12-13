import Swinub
import Testing

@Suite
struct UmbrellaTests {
    @Test func umbrellaReExportsCoreAndFoundation() {
        // A Core type reached through the umbrella re-export.
        let cursor = NextCursor(maxID: "1")
        #expect(cursor.maxID == "1")
    }
}

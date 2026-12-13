import Foundation
import SwinubCore
import Testing

@Suite
struct PreferencesTests {
    @Test func nilKey() async throws {
        let json = """
            {
                
            }
            """
        let object = try JSONDecoder().decode(Preferences.self, from: Data(json.utf8))
        #expect(object.postingDefaultVisibility == nil)
    }

    @Test func key() async throws {
        let json = """
            {
                "posting:default:visibility" : "Hello",
                "posting:default:sensitive" : false
            }
            """
        let object = try JSONDecoder().decode(Preferences.self, from: Data(json.utf8))
        #expect(object.postingDefaultVisibility == .init(rawValue: "Hello"))
    }
}

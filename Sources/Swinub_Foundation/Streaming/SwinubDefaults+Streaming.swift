import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

@MainActor
private var streamingSessionStorage: any StreamingSession = URLSession.shared

extension SwinubDefaults {
    @MainActor
    public static var streamingSession: any StreamingSession {
        get { streamingSessionStorage }
        set { streamingSessionStorage = newValue }
    }
}

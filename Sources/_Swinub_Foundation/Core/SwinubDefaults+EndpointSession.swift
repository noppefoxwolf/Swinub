import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore

@MainActor
private var sessionStorage: any EndpointSession = URLSession.shared

extension SwinubDefaults {
    @MainActor
    public static var session: any EndpointSession {
        get { sessionStorage }
        set { sessionStorage = newValue }
    }
}

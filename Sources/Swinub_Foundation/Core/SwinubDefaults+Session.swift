import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Swinub_Core

@MainActor
private var sessionStorage: any Session = URLSession.shared

extension SwinubDefaults {
    @MainActor
    public static var session: any Session {
        get { sessionStorage }
        set { sessionStorage = newValue }
    }
}

import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import SwinubCore
import _Swinub_Foundation
import Testing

@Suite
struct GetNodeInfoTests {
    @Test(.enabled(if: !isRunningInCI()))
    func getNodeInfo() async throws {
        let request = GetWellKnownNodeInfo(host: "mstdn.jp")
        let (response, _) = try await URLSession.shared.response(for: request)
        #expect(response.links.count == 1)
        let link = response.links.max(by: { $0.rel < $1.rel })!
        #expect(link.rel == .v20)
        let request2 = GetNodeInfo(link: link)
        let (response2, _) = try await URLSession.shared.response(for: request2)
        #expect(response2.version == "2.0")
        #expect(response2.openRegistrations == true)
    }
}

func isRunningInCI() -> Bool {
    let environment = ProcessInfo.processInfo.environment

    let ciEnvironments = [
        "GITHUB_ACTIONS",
        "TRAVIS",
        "CIRCLECI",
        "GITLAB_CI",
        "JENKINS_HOME",
        "APPVEYOR",
    ]

    for ciEnv in ciEnvironments {
        if environment[ciEnv] != nil {
            return true
        }
    }

    return false
}

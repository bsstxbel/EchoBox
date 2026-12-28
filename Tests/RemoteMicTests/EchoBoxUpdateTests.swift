import Foundation
import Testing
@testable import RemoteMic

struct EchoBoxUpdateTests {
    @Test func previewAndRelease() throws {
        for tag in ["v1.0.0-preview.3", "v1.0.1"] {
            let name = "EchoBox-\(tag.dropFirst())-macos-arm64.zip"
            let json = #"[{"tag_name":"\#(tag)","draft":false,"assets":[{"name":"\#(name)","size":99,"digest":"sha256:abc","browser_download_url":"https://github.com/bsstxbel/EchoBox/releases/download/\#(tag)/\#(name)"}]}]"#
            #expect(try EchoBoxUpdate.asset(Data(json.utf8)).name == name)
            for bad in [json.replacingOccurrences(of: "bsstxbel", with: "someone"),
                        json.replacingOccurrences(of: "false", with: "true"),
                        json.replacingOccurrences(of: "macos-arm64", with: "source")] {
                #expect(throws: (any Error).self) { try EchoBoxUpdate.asset(Data(bad.utf8)) }
            }
        }
    }

    @Test func livePreviewWhenRequested() async throws {
        guard let path = ProcessInfo.processInfo.environment["ECHOBOX_TEST_SIGNED_APP"] else { return }
        let expected = try #require(ProcessInfo.processInfo.environment["ECHOBOX_TEST_BUILD"].flatMap(Int.init))
        let app = URL(fileURLWithPath: path)
        let package = try await EchoBoxUpdate.check(installed: app, current: expected - 1)
        defer { package?.discard() }
        #expect(package?.build == expected)
        let old = try await EchoBoxUpdate.check(installed: app, current: expected)
        defer { old?.discard() }
        #expect(old == nil)
    }
}

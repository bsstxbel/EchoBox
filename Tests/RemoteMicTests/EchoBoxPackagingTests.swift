import Foundation
import Testing
@testable import RemoteMic

@Suite("EchoBox local build")
struct EchoBoxPackagingTests {
    private func contents(_ relativePath: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(relativePath), encoding: .utf8)
    }

    @Test func localArchiveUsesTheIndependentIdentityAndIcon() throws {
        let build = try contents("scripts/package-rc003-app.sh")
        let install = try contents("scripts/install-rc003-app.sh")
        for script in [build, install] {
            #expect(script.contains("config/rc003-signing.sha1"))
            #expect(script.contains("local.xiaomi.bluetoothremote"))
            #expect(script.contains("certificate leaf"))
            #expect(!script.contains("--sign - "))
        }
        #expect(build.contains("--disable-keychain"))
        #expect(build.contains("Resources/XiaomiRemote.icon"))
        #expect(!build.contains("Resources/AppIcons"))
        #expect(!build.contains("Resources/Onboarding"))
        let root = try contents("Sources/RemoteMic/RemoteMicRootView.swift")
        #expect(root.contains("if RC003ConnectionPolicy.isRestrictedBuild || settings.isOnboardingComplete"))
        let app = try contents("Sources/RemoteMic/RemoteMicApp.swift")
        #expect(!app.contains("NSWorkspace.shared.open(AppLinks.githubRepository)"))
        #expect(!build.contains("Sparkle.framework"))
        #expect(build.contains("prepare-echobox-resources.py"))
        let resources = try contents("scripts/prepare-echobox-resources.py")
        #expect(resources.contains("voice_input.steps.microphone"))
        #expect(resources.contains("EchoBox Configuration"))
        #expect(install.contains("verify(Path(staging) / target.name)"))
    }

    @Test func archivedExecutablesCannotDiscloseLocalBuildPaths() throws {
        let script = try contents("scripts/package-rc003-app.sh")
        let strip = try #require(script.range(of: "xcrun strip -S"))
        let sign = try #require(script.range(of: "codesign --verbose"))
        let inspect = try #require(script.range(of: "Local build path found"))
        let publish = try #require(script.range(of: "mv \"$temp/app.zip\""))
        #expect(strip.lowerBound < sign.lowerBound)
        #expect(sign.lowerBound < inspect.lowerBound)
        #expect(inspect.lowerBound < publish.lowerBound)
        #expect(script.contains("MacOS/RemoteMic"))
        #expect(script.contains("Helpers/SayAllMCP"))
        #expect(script.contains("/Users/"))
    }

    @Test func importedRemoteProfilesDoNotExposeOtherDevices() {
        #expect(RC003ConnectionPolicy.shows(.rc003))
        #expect(!RC003ConnectionPolicy.shows(.rc001))
        #expect(!RC003ConnectionPolicy.shows(.appleSiriRemoteA2540))
        #expect(!RC003ConnectionPolicy.shows(.chromecastVoiceRemote))
    }

    @Test func settingsKeepBackupAndLogsWithoutTutorial() throws {
        let source = try contents("Sources/RemoteMic/SettingsView.swift")
        #expect(!source.contains("local.settings.tutorial"))
        for language in ["zh-Hans", "en"] {
            let strings = try contents("Resources/\(language).lproj/Localizable.strings")
            #expect(!strings.contains("local.settings.tutorial"))
            #expect(strings.contains("voice_input.steps.microphone"))
            #expect(strings.contains("local.settings.backup"))
            #expect(strings.contains("local.settings.logs"))
        }
    }
}

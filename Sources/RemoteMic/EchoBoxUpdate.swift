import AppKit
import CryptoKit
import Security
import SwiftUI

enum EchoBoxUpdate {
    struct Release: Decodable {
        let tag_name: String
        let draft: Bool
        let assets: [Asset]
    }
    struct Asset: Decodable, Sendable {
        let name: String
        let size: Int
        let digest: String?
        let browser_download_url: URL
    }
    enum Failure: Error { case feed, invalid, install }
    struct Package: Sendable {
        let folder: URL
        let build: Int
        var app: URL { folder.appendingPathComponent("回声盒.app") }
        func discard() { try? FileManager.default.removeItem(at: folder) }
    }

    static func asset(_ data: Data) throws -> Asset {
        let releases = try JSONDecoder().decode([Release].self, from: data)
        for release in releases where !release.draft {
            let tag = release.tag_name
            guard tag.range(of: #"^v[0-9]+\.[0-9]+\.[0-9]+(-preview\.[0-9]+)?$"#, options: .regularExpression) != nil else { continue }
            let name = "EchoBox-\(tag.dropFirst())-macos-arm64.zip"
            guard let file = release.assets.first(where: { $0.name == name }) else { continue }
            guard file.browser_download_url.absoluteString == "https://github.com/bsstxbel/EchoBox/releases/download/\(tag)/\(name)",
                  (1...150_000_000).contains(file.size), file.digest?.hasPrefix("sha256:") == true
            else { throw Failure.invalid }
            return file
        }
        throw Failure.feed
    }

    static func run(_ path: String, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw Failure.invalid }
    }

    static func verifiedBuild(_ url: URL, matching installed: URL) throws -> Int {
        // Use the running distribution's leaf certificate, including for self-signed local builds.
        var code: SecStaticCode?
        var info: CFDictionary?
        guard SecStaticCodeCreateWithPath(installed as CFURL, [], &code) == errSecSuccess, let code,
              SecCodeCopySigningInformation(code, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
              let chain = (info as? [String: Any])?[kSecCodeInfoCertificates as String] as? [SecCertificate],
              let leaf = chain.first else { throw Failure.invalid }
        let pin = Insecure.SHA1.hash(data: SecCertificateCopyData(leaf) as Data).map { String(format: "%02X", $0) }.joined()
        let requirement = #"identifier "local.xiaomi.bluetoothremote" and certificate leaf = H"\#(pin)""#
        try run("/usr/bin/codesign", ["--verify", "--deep", "--strict", "-R=" + requirement, url.path])
        let data = try Data(contentsOf: url.appendingPathComponent("Contents/Info.plist"))
        guard let dict = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              dict["CFBundleIdentifier"] as? String == "local.xiaomi.bluetoothremote",
              dict["CFBundleExecutable"] as? String == "RemoteMic",
              let version = dict["CFBundleVersion"] as? String, let build = Int(version), build > 0
        else { throw Failure.invalid }
        return build
    }

    static func check(installed: URL, current: Int) async throws -> Package? {
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: URL(string: "https://api.github.com/repos/bsstxbel/EchoBox/releases?per_page=30")!)
        request.setValue("EchoBox-macOS", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 25
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw Failure.feed }
        let file = try asset(data)
        let (zip, result) = try await session.download(from: file.browser_download_url)
        let fm = FileManager.default
        defer { try? fm.removeItem(at: zip) }
        guard (result as? HTTPURLResponse)?.statusCode == 200 else { throw Failure.feed }
        let bytes = try Data(contentsOf: zip, options: .mappedIfSafe)
        guard bytes.count == file.size,
              file.digest == "sha256:" + SHA256.hash(data: bytes).map({ String(format: "%02x", $0) }).joined()
        else { throw Failure.invalid }
        let folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: folder, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        var keep = false
        defer { if !keep { try? fm.removeItem(at: folder) } }
        try run("/usr/bin/ditto", ["-x", "-k", "--norsrc", "--noextattr", "--noacl", zip.path, folder.path])
        let app = folder.appendingPathComponent("回声盒.app")
        let build = try verifiedBuild(app, matching: installed)
        guard build > current else { return nil }
        keep = true
        return Package(folder: folder, build: build)
    }

    static func exchange(_ package: Package, installed: URL, current: Int) throws {
        guard installed.path == "/Applications/回声盒.app",
              installed.resolvingSymlinksInPath().path == installed.path,
              package.build > current,
              try verifiedBuild(installed, matching: installed) == current,
              try verifiedBuild(package.app, matching: installed) == package.build,
              renamex_np(installed.path, package.app.path, UInt32(RENAME_SWAP)) == 0
        else { throw Failure.install }
    }
}

@MainActor
final class EchoBoxUpdater: ObservableObject {
    @Published var busy = false
    @Published var message = "local.update.hint"
    @Published var package: EchoBoxUpdate.Package?
    isolated deinit { package?.discard() }

    func perform() {
        guard !busy, let version = Bundle.main.infoDictionary?["CFBundleVersion"] as? String,
              let build = Int(version) else { return }
        let target = Bundle.main.bundleURL
        busy = true
        if let candidate = package {
            do {
                try EchoBoxUpdate.exchange(candidate, installed: target, current: build)
                let relaunch = Process()
                relaunch.executableURL = URL(fileURLWithPath: "/bin/sh")
                relaunch.arguments = ["-c", #"while kill -0 "$1" 2>/dev/null; do sleep 0.2; done; /usr/bin/open "$2""#,
                                      "EchoBox", String(ProcessInfo.processInfo.processIdentifier), target.path]
                do { try relaunch.run() }
                catch {
                    if renamex_np(target.path, candidate.app.path, UInt32(RENAME_SWAP)) != 0 {
                        package = nil
                        message = "local.update.reopen"
                        return
                    }
                    throw error
                }
                package = nil
                try? FileManager.default.trashItem(at: candidate.app, resultingItemURL: nil)
                candidate.discard()
                NSApp.terminate(nil)
            } catch {
                message = "local.update.install_error"
                busy = false
                package = nil
                candidate.discard()
            }
            return
        }
        message = "local.update.checking"
        Task {
            defer { busy = false }
            do {
                package = try await EchoBoxUpdate.check(installed: target, current: build)
                message = package == nil ? "local.update.latest" : "local.update.ready"
            } catch EchoBoxUpdate.Failure.invalid {
                message = "local.update.invalid"
            } catch {
                message = "local.update.error"
            }
        }
    }
}

<img src="Screenshots/echobox/app-icon.png" alt="" align="right" width="88">

# EchoBox · 回声盒

[简体中文](README.md) · [Install and first launch](#install-and-first-launch) · [Quick start](#quick-start) · [Profiles](#three-button-profiles) · [Offline checker](#offline-checker) · [Build from source](DOCUMENTATION.en.md)

Use a Xiaomi Bluetooth Remote 2 Pro to control your Mac. Tap OK to send Return or hold it to copy a selection. Switch to Preview and use the up and down buttons to page through a document.

**[Download DMG for Apple silicon](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/EchoBox-1.0.0-preview.2-macos-arm64.dmg)**　·　[App ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/EchoBox-1.0.0-preview.2-macos-arm64.zip)　·　[Source](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/EchoBox-1.0.0-preview.2-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/SHA256SUMS.txt)

**1.0.0 Preview 2 · Build 49**　macOS 14 or later · RC003 and RC003-MS · English and Simplified Chinese

> This preview is locally signed and has not been notarized by Apple. macOS may block the first launch. Check the download source and checksum before following the [illustrated guide](#install-and-first-launch).

![Button Mapping with Return on a single press of OK and Copy on a long press](Screenshots/echobox/buttons-en.png)

The OK button above matches the [Confirm & Copy profile](examples/quick-copy.json). A tap and a long press each have their own action. The other buttons remain independently configurable.

## Install and first launch

### 1. Download and verify

Choose the [DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/EchoBox-1.0.0-preview.2-macos-arm64.dmg) or [ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/EchoBox-1.0.0-preview.2-macos-arm64.zip) from the [project release page](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.2). Both contain the same complete app. If you are upgrading, export a backup in EchoBox **Settings** and quit the previous version first.

<details>
<summary>How do I verify the SHA-256 checksum?</summary>

If you saved the file in Downloads, run this command in Terminal. For the app ZIP, change the filename extension from `.dmg` to `.zip`.

```sh
shasum -a 256 "$HOME/Downloads/EchoBox-1.0.0-preview.2-macos-arm64.dmg"
```

Compare all 64 characters with the entry for the same filename in [SHA256SUMS.txt](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.2/SHA256SUMS.txt). The DMG for this release has SHA-256 `15e0970cda0abf50c7692fa20fff36d8d41c9f8a170c53c1e3278b7b2ee88750`. **Stop if the values differ.**

</details>

### 2. Drag EchoBox to Applications

Double-click the DMG. Drag the app on the left to **Applications** on the right. Wait for the copy to finish, then eject EchoBox in Finder. If you chose the ZIP, unzip it and move `回声盒.app` to Applications.

![The EchoBox disk image in Finder with the app on the left and the Applications folder on the right](Screenshots/install/drag-to-install.png)

### 3. Open EchoBox from Applications

Double-click **EchoBox**. Finder may show the name `回声盒.app`. If it opens normally, continue to [Quick start](#quick-start).

If macOS **can’t verify the developer** or **can’t check the app for malicious software**, dismiss the alert. Proceed only if you trust the source, the checksum matches and you understand the risk. **Stop if macOS says the app is damaged, will harm your Mac or contains malware.**

1. Go to **System Settings → Privacy & Security** and scroll to **Security**.
2. Find the notice for EchoBox and click **Open Anyway**. Some versions show **Open** first.
3. Check the app name, confirm and authenticate if prompted. Leave system-wide security protections enabled.

![Illustrated path through System Settings, Privacy and Security, and Security to Open Anyway for EchoBox](Screenshots/install/first-open-en.png)

The illustration may differ from your version of macOS. [Apple’s guide](https://support.apple.com/en-us/guide/mac-help/mh40616/mac) notes that the button is available for about an hour after a launch attempt. If the DMG fails to mount without a security warning, you can download and verify the ZIP separately. For other alerts, see [Apple’s safety guidance](https://support.apple.com/en-us/102445).

## Quick start

Button mapping and scrolling work without an audio driver. After opening the app, grant permissions for the features you use.

1. Pair the remote in macOS Bluetooth settings. Open **Connect** in EchoBox and check that the remote is connected.
2. In **Settings**, check Bluetooth, Input Monitoring and Accessibility. Some versions of macOS label the last permission **Device Control and Data Access**.
3. In **Buttons**, turn on **Custom Buttons**, select **OK** and assign **Copy** to **Long Press**. Select a line in Notes and hold OK. Move the cursor to an empty line and press ⌘V to check the result.

## Three button profiles

| Profile | Where it works | What to press |
| --- | --- | --- |
| [Confirm & Copy](examples/quick-copy.json) | Select manually | Tap OK for Return. Hold OK to copy. |
| [Reading](examples/reading.json) | Preview | Press Up or Down to turn a page. Hold either button to jump to the top or bottom. |
| [Browser Tabs](examples/browser-tabs.json) | Safari | Use Left and Right to switch tabs. Press Menu to find text on the page. |

Download the raw JSON file you want. Export a backup in **Settings** first. Then open **Profiles**, click **Import** and review the confirmation dialog. Each file adds one profile. Unassigned gestures keep their base mappings.

With automatic switching enabled, the last two profiles follow the active app. EchoBox preserves existing app assignments. If a profile does not activate, check for a conflicting assignment or a locked profile.

### Offline checker

Run this command from the repository root with Python 3.9 or later. It uses only the standard library.

```sh
python3 tools/check_profiles.py examples/*.json
```

Expect three `OK` lines covering nine button assignments. To check one file, replace the final argument with its path. The checker reads the supplied files locally. It makes no network requests, imports no settings and runs no button actions. An error includes a field path when available and produces a nonzero exit code.

<details>
<summary>Which fields can I edit?</summary>

Keep the existing `format` and integer `version`. A file may contain 1–100 profiles and up to 2,000,000 bytes. Give each copy a new UUID. On macOS you can generate one with `uuidgen` in Terminal.

| Field | Meaning |
| --- | --- |
| `id`, `name` | A unique hyphenated UUID and a name of 1–80 printable characters. |
| `applicationIDs` | Optional array of up to 50 bundle identifiers such as `com.apple.Preview`. Use an empty list for manual selection. Each app may appear once per file. |
| `bindings` | Each entry specifies `button`, `trigger` and `configured.action`. Each button and gesture combination must be unique within a profile. |
| `holdModes` | Use `{}` to inherit existing settings, or set a specific button to `"once"` to run its action only once per hold. |

Choose `singleClick`, `doubleClick` or `longPress` as the trigger. The [checker](tools/check_profiles.py) lists the supported buttons and basic actions at the top. It checks the example format only. Use the app for full exports containing custom shortcuts, workflows or device IDs, and for `.echobox` backups.

Run the checker’s own tests with `python3 -m unittest discover -s tools`.

</details>

## Hold to speak, release to finish

In **Connect**, choose a two-channel virtual microphone. Select the same device as the input in your dictation tool. You can use an existing compatible device or install BlackHole 2ch separately.

In **Voice**, choose the tool and match its shortcut. To try Typeless, click the test field, hold the voice button, speak and release. EchoBox sends the start and stop shortcuts. The dictation tool handles recognition and text entry.

![Voice Input in dark mode showing the Fn trigger for Typeless and the steps to try dictation](Screenshots/echobox/voice-en.png)

## Scroll the document, keep the sidebar still

In **Focus**, choose the app, click **Learn Scroll Region** and select the document pane. Check the result with **Test Page Up** and **Test Page Down**. You can separately choose which text field should receive focus when the app opens.

![Focus and Scrolling showing separate controls for the text field and scroll region in Notes](Screenshots/echobox/focus-en.png)

- **Global Navigation**　Assign this to a spare button so the arrows, OK and Back stay available. Move the blue outline with the arrows and press OK to activate a control. Hold OK for a free pointer and press Back to return to the outline.
- **Actions**　Combine opening an app, waiting, focusing a field and sending a shortcut. Test the sequence before assigning it to a button.
- **Phrases**　Save up to five replies per group. Bind **Open Common Phrases** to a gesture to choose a reply from the remote.

## History and privacy

**Echo** starts with history off. When enabled, you can limit capture to specific apps, choose whether to keep recordings and search by app or text. Keep entries for 7, 30 or 90 days, or indefinitely. Local MCP clients require separate authorization. Your dictation tool handles audio according to its own settings and terms.

The app screenshots use demo data. The installation image shows the real Finder window. The settings image is an illustration. Keep personal backups, recordings, transcripts, logs and authorization details out of public reports.

## Source and license

[Build, test and sign locally](DOCUMENTATION.en.md) · [Release notes](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.2) · [Copyright and attribution](COPYRIGHT.en.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

This repository includes the complete app source, resources, tests and packaging scripts for the preview. Code is licensed under [GPL-3.0-only](LICENSE.md). The examples and checker work independently.

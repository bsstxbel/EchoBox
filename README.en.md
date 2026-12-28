<img src="Screenshots/echobox/app-icon.png" alt="" align="right" width="88">

# EchoBox · 回声盒

[简体中文](README.md) · [Install and first launch](#install-and-first-launch) · [Quick start](#quick-start) · [Profiles](#three-button-profiles) · [Build from source](DOCUMENTATION.en.md)

**Turn your Xiaomi Bluetooth Remote 2 Pro into a one-handed controller for your Mac.** Flip through a PDF, switch Safari tabs and dictate a note without reaching for the keyboard.

**[Download DMG for Apple silicon](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)**　·　[App ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.zip)　·　[Source](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/SHA256SUMS.txt)

**1.0.0 Preview 3 · Build 56**　macOS 14 or later · RC003 and RC003-MS · English and Simplified Chinese

> This preview is locally signed and has not been notarized by Apple. macOS may block the first launch. Check the download source and checksum before following the [illustrated guide](#install-and-first-launch).

## One remote, a different layout in every app

Tap OK for Return, double-tap to paste and hold to copy. Teach EchoBox your timing, then let it switch profiles as you move between apps. Try the [three ready-made profiles](#three-button-profiles) for copying text, reading PDFs and browsing Safari.

![Tap OK for Return or hold to copy](Screenshots/echobox/buttons-en.png)

**Build a shortcut for an entire routine.** Open your notes app, wait for its window and focus the editor with a single press. Keep frequent replies in groups and choose one with the remote.

## Navigate a window from across the room

Bind **Global Navigation** to a spare button. Move down a sidebar, press right to enter the next pane and press OK to activate the highlighted control. Going back the other way now prioritizes your previous selection when it is still in place.

<p align="center"><img src="Screenshots/echobox/navigation-en.png" width="600" alt="Arrows select, OK activates, hold OK for pointer mode, volume keys scroll"></p>

Hold a volume key to scroll the pane under the selection. For controls that the app does not expose to Accessibility, hold OK to steer the pointer, then press Back to resume selection.

## Three ways to see your voice in the menu bar

![Live waveform, timer ring and battery with elapsed seconds](Screenshots/echobox/menu-en.png)

Watch the waveform respond, glance at the ring or read the exact seconds. The last style shows battery level while idle. Set your own yellow and red time reminders.

## Find the sentence you just dictated

With **Echo** history enabled for a supported app, search by a word or app name and copy the text into a note. Keep audio separately if you want to replay the original before quoting it.

![Search, audio playback and weekly usage](Screenshots/echobox/echo-en.png)

*Illustration with sample data.*

| What you want to know | Where to look |
| --- | --- |
| How much did I dictate this week? | Daily and weekly voice duration trends |
| Which button deserves the easiest gesture? | Button counts and the heatmap |
| Which layout do I actually use? | Profile activity and estimated time in use |

History starts off. Choose allowed apps and keep entries for 7, 30 or 90 days, or indefinitely. Local MCP clients need separate permission. Your dictation tool has its own audio and privacy policies.

**[Get EchoBox for Mac](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)** · [Installation guide](#install-and-first-launch)

## Scroll the document, keep the sidebar still

In **Focus**, choose the app, click **Learn Scroll Region** and select the document pane. Check the result with **Test Page Up** and **Test Page Down**. You can separately choose which text field should receive focus when the app opens.

![Focus and Scrolling showing separate controls for the text field and scroll region in Notes](Screenshots/echobox/focus-en.png)

## Hold to speak, release to finish

In **Connect**, choose a two-channel virtual microphone. Select the same device as the input in your dictation tool. You can use an existing compatible device or install BlackHole 2ch separately.

In **Voice**, choose the tool and match its shortcut. To try Typeless, click the test field, hold the voice button, speak and release. EchoBox sends the start and stop shortcuts. The dictation tool handles recognition and text entry.

![Voice Input in dark mode showing the Fn trigger for Typeless and the steps to try dictation](Screenshots/echobox/voice-en.png)

## Install and first launch

From Preview 3 onward, go to **Settings → General → Software Update** to check GitHub for stable and preview releases. EchoBox downloads the ZIP to verify its checksum, signature and build number before offering to install and restart.

### 1. Download and verify

Choose the [DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg) or [ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.zip) from the [project release page](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.3). Both contain the same complete app. If you are upgrading, export a backup in EchoBox **Settings** and quit the previous version first.

<details>
<summary>How do I verify the SHA-256 checksum?</summary>

If you saved the file in Downloads, run this command in Terminal. For the app ZIP, change the filename extension from `.dmg` to `.zip`.

```sh
shasum -a 256 "$HOME/Downloads/EchoBox-1.0.0-preview.3-macos-arm64.dmg"
```

Compare all 64 characters with the entry for the same filename in [SHA256SUMS.txt](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/SHA256SUMS.txt). The DMG for this release has SHA-256 `0cef18af82926ad7a4c064db1b06df9edfa90150f8cf313e28921361a69335f6`. **Stop if the values differ.**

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

<details>
<summary>Validate profile files locally</summary>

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

</details>

The app screenshots use demo data. The installation image shows the real Finder window. The settings image is an illustration. Keep personal backups, recordings, transcripts, logs and authorization details out of public reports.

## Source and license

[Build, test and sign locally](DOCUMENTATION.en.md) · [Release notes](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.3) · [Copyright and attribution](COPYRIGHT.en.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

This repository includes the complete app source, resources, tests and packaging scripts for the preview. Code is licensed under [GPL-3.0-only](LICENSE.md). The examples and checker work independently.

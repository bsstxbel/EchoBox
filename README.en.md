# <img src="Screenshots/echobox/app-icon.png" alt="" width="40" height="40" align="left">&nbsp;EchoBox · 回声盒

[简体中文](README.md) · [Install and first launch](#install-and-first-launch) · [Quick start](#quick-start) · [Codex controls](#codex-controls) · [Build from source](DOCUMENTATION.en.md)

**Voice control for AI agents on macOS**

EchoBox connects the Xiaomi Bluetooth Remote 2 Pro to your Mac. Use the remote to dictate instructions, switch conversations and review responses in Codex.

**[Download DMG for Apple silicon](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg)**　·　[App ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.zip)　·　[Source](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/SHA256SUMS.txt)

**1.0.0 Preview 4 · Build 59**　macOS 14 or later · RC003 and RC003-MS · English and Simplified Chinese

> This preview is locally signed and has not been notarized by Apple. macOS may block the first launch. Check the download source and checksum before following the [illustrated guide](#install-and-first-launch).

## Voice input and task submission

EchoBox routes microphone audio to a dictation tool such as Typeless. The tool transcribes the instruction into the active text field. A separate button assignment sends the text to the agent after review.

![Voice Input in dark mode showing the Fn trigger for Typeless and the steps to try dictation](Screenshots/echobox/voice-en.png)

## Codex controls

The following layout can be configured in **Buttons**.

| Button | Action | Use |
| --- | --- | --- |
| Home | Open Codex | Return from your browser or editor |
| Menu | Choose a Chat | Move with Up and Down, press OK to open or Back to cancel |
| Tap OK | Return | Send after reviewing the text. Use ⌘ Return if your app requires it |
| Hold OK | Focus Input Field | Return to the composer for a follow-up |
| Up and Down | Page Up and Page Down | Read long replies and code changes |

**Choose a Chat** supports the Codex and ChatGPT desktop apps when the sidebar is open and the current conversation is visible. Dedicated buttons can also launch Claude or Cursor.

![Tap OK for Return or hold to copy](Screenshots/echobox/buttons-en.png)

*The screenshot shows [Confirm & Copy](examples/quick-copy.json). For the layout above, change the long press from Copy to Focus Input Field.*

Each button supports separate actions for single, double and long presses. A sequence can launch Codex, wait for the window and focus the input field. Common Phrases stores frequently used instructions. [Button profiles](#three-button-profiles) can switch automatically with the active app.

## Global Navigation

When you start navigation, the selection prioritizes input fields. It skips the window’s close, minimize, zoom and full-screen buttons.

Global Navigation moves the selection between controls in the active window. The arrow keys move the blue outline and OK activates the selected control. Vertical navigation prioritizes controls in the same column. Reversing direction returns to the previous control when possible.

<p align="center"><img src="Screenshots/echobox/navigation-en.png" width="600" alt="Arrows select, OK activates, hold OK for pointer mode, volume keys scroll"></p>

The volume buttons scroll the selected pane. Holding a button accelerates scrolling. For controls that do not support selection, hold OK to use the pointer and press Back to resume selection. Exiting Global Navigation restores the original bindings.

## Voice indicators in the menu bar

![Live waveform, timer ring and battery with elapsed seconds](Screenshots/echobox/menu-en.png)

The menu bar can display a live waveform, a 60-second timer ring or elapsed seconds with battery level shown while idle. Yellow and red alerts have independent time thresholds.

## Voice history and statistics

Echo supports full-text search and filtering by app. Saved instructions can be copied into another conversation. Audio playback is available when recording retention is enabled.

![Search, audio playback and weekly usage](Screenshots/echobox/echo-en.png)

*Illustration with sample data.*

Statistics include daily and weekly voice duration, a button heatmap, gesture counts and estimated time per profile.

History is disabled by default. Recording can be limited to selected apps, with retention periods of 7, 30 or 90 days or indefinite storage. Access through MCP requires separate authorization. Voice input works independently of history and MCP. Audio processing depends on the selected dictation tool.

**[Get EchoBox for Mac](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg)** · [Installation guide](#install-and-first-launch)

## Install and first launch

From Preview 3 onward, go to **Settings → General → Software Update** to check GitHub for stable and preview releases. EchoBox downloads the ZIP to verify its checksum, signature and build number before offering to install and restart.

### 1. Download and verify

Choose the [DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg) or [ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.zip) from the [project release page](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.4). Both contain the same complete app. If you are upgrading, export a backup in EchoBox **Settings** and quit the previous version first.

<details>
<summary>How do I verify the SHA-256 checksum?</summary>

If you saved the file in Downloads, run this command in Terminal. For the app ZIP, change the filename extension from `.dmg` to `.zip`.

```sh
shasum -a 256 "$HOME/Downloads/EchoBox-1.0.0-preview.4-macos-arm64.dmg"
```

Compare all 64 characters with the entry for the same filename in [SHA256SUMS.txt](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/SHA256SUMS.txt). The DMG for this release has SHA-256 `69d9ab283496c42e3668639ff2d9c624c970c479b38fa6bd96f9b9ef78c16d73`. **Stop if the values differ.**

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

You’ll need a dictation tool and a compatible two-channel virtual microphone for voice input. Button mapping and scrolling work without an audio driver.

1. Pair the remote in macOS Bluetooth settings. Open **Connect** in EchoBox and check that the remote is connected.
2. In **Settings**, check Bluetooth, Input Monitoring and Accessibility. Some versions of macOS label the last permission **Device Control and Data Access**.
3. In **Connect**, choose a two-channel virtual microphone such as BlackHole 2ch. Select the same device in your dictation tool.
4. In **Voice**, match the shortcut to your dictation tool. Click the test field, hold the voice button and speak. Release and check the text.
5. Enable **Custom Buttons** in **Buttons** and set up the [Codex controls](#codex-controls). In **Focus**, teach EchoBox the input field and the conversation pane so page turns scroll the reply.

<details>
<summary>Input and scroll region settings in Notes</summary>

![Focus and Scrolling showing separate controls for the text field and scroll region in Notes](Screenshots/echobox/focus-en.png)

</details>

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

[Build, test and sign locally](DOCUMENTATION.en.md) · [Release notes](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.4) · [Copyright and attribution](COPYRIGHT.en.md) · [Third-party notices](THIRD_PARTY_NOTICES.md)

This repository includes the complete app source, resources, tests and packaging scripts for the preview. Code is licensed under [GPL-3.0-only](LICENSE.md). The examples and checker work independently.

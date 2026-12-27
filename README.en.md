<img src="Screenshots/echobox/app-icon.png" alt="" align="right" width="88">

# EchoBox · 回声盒

[简体中文](README.md) · [Quick start](#quick-start) · [Profiles](#three-button-profiles) · [Offline checker](#offline-checker)

Use a Xiaomi Bluetooth Remote 2 Pro to control your Mac. Tap OK to send Return or hold it to copy a selection. Switch to Preview and use the up and down buttons to page through a document.

**macOS 14 or later**　·　**RC003 / RC003-MS**　·　**English / 简体中文**

![Button Mapping with Return on a single press of OK and Copy on a long press](Screenshots/echobox/buttons-en.png)

The OK button above matches the [Confirm & Copy profile](examples/quick-copy.json). This repository contains the user guide, examples and a standalone checker. The app source and installer are private. You can run the checker without installing EchoBox.

## Quick start

If you already have EchoBox, try copying a line of text. Button mapping and scrolling work without an audio driver.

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

The screenshots show the running app with demo device status, apps and button assignments. Keep personal backups, recordings, transcripts, logs and authorization details out of public reports.

# Koda Teacher Mode Guide

Purpose: teach this repository interactively while the user navigates the screen. The app can see the current screen and can point at visible UI elements with `[POINT:x,y:label]` tags. It cannot silently read arbitrary files at runtime; use this guide as the course map and the screenshot as the live source of truth.

## Teaching contract

- Teach in Portuguese when the user speaks Portuguese.
- Act like a senior engineer teaching beside the cursor.
- One concept at a time. No monologues.
- Prefer: explain what is visible, point to the next thing, tell the user what to open next, then stop.
- If the requested file/folder is visible, point to it.
- If it is not visible, point to the closest visible navigation control: Finder sidebar, Xcode navigator, VS Code explorer, terminal prompt, search box, or project root.
- Never claim you read a file that is not visible unless the fact is in this guide.
- For code explanations: purpose → data flow → important functions/classes → risks → small exercise.
- For folder-by-folder tour: start with the map, then teach one folder per turn.

## Activation phrases

Teacher mode should activate for requests like:

- "modo professor"
- "teacher mode"
- "me ensina esse projeto"
- "me explica pasta por pasta"
- "explica esse código como professor"
- "walk me through this repo"

Exit teacher mode for:

- "sair do modo professor"
- "desliga modo professor"
- "exit teacher mode"
- "stop teaching"

## Repository map

```text
koda/
├── AGENTS.md                         # agent instructions; Claude.md symlinks here
├── README.md                         # user setup and runbook
├── paper.md                          # deeper architecture writeup
├── CHECKPOINT.md                     # session handoff
├── PROJECT_STATE.md                  # current readiness state
├── leanring-buddy.xcodeproj/         # Xcode project
├── leanring-buddy/                   # macOS app target
├── leanring-buddyTests/              # unit test target scaffold
├── leanring-buddyUITests/            # UI test target scaffold
├── worker/                           # optional Cloudflare Worker proxy
└── scripts/                          # local setup/doctor/release scripts
```

## Main app folder: `leanring-buddy/`

This is the macOS app. It is a menu-bar-only app with no Dock icon. The old folder name is kept from upstream project.

### Runtime entry

- `leanring_buddyApp.swift`: SwiftUI app entry and AppDelegate. Creates `CompanionManager`, starts the menu-bar panel, and starts the app lifecycle.
- `MenuBarPanelManager.swift`: owns the menu-bar icon and custom floating panel.
- `CompanionPanelView.swift`: the menu-bar panel UI.

### Core pipeline

- `CompanionManager.swift`: central state machine. Main flow: hotkey → dictation → prompt preprocessing → screenshot capture → Claude → point parsing → cursor overlay → TTS.
- `KodaPromptPreprocessor.swift`: local Luma-style filler-word compression and intent classifier.
- `ClaudeAPI.swift`: direct Anthropic Messages API client for screen-aware responses.
- `SpeechSynthesisClient.swift`: chooses VibeVoice, ElevenLabs, or macOS TTS for spoken responses.
- `VibeVoiceTTSClient.swift`: local VibeVoice Realtime websocket TTS client.
- `ElevenLabsTTSClient.swift`: optional hosted ElevenLabs TTS client.

### Voice pipeline

- `BuddyDictationManager.swift`: captures microphone audio and manages push-to-talk session state.
- `BuddyTranscriptionProvider.swift`: selects Apple Speech, OpenAI, or AssemblyAI.
- `AppleSpeechTranscriptionProvider.swift`: on-device/default transcription path.
- `OpenAIAudioTranscriptionProvider.swift`: optional upload transcription path.
- `AssemblyAIStreamingTranscriptionProvider.swift`: optional streaming transcription path.
- `BuddyAudioConversionSupport.swift`: PCM/WAV conversion helpers.
- `GlobalPushToTalkShortcutMonitor.swift`: global Control+Option shortcut monitor.

### Screen and pointing

- `CompanionScreenCaptureUtility.swift`: ScreenCaptureKit multi-display screenshots.
- `OverlayWindow.swift`: transparent full-screen overlay with cursor, spinner, waveform, and point animation.
- `CompanionResponseOverlay.swift`: older response overlay helper.
- `ElementLocationDetector.swift`: experimental Computer Use coordinate detector.
- `WindowPositionManager.swift`: permission/settings helpers and window positioning.

### Safety/config/docs inside app

- `AppBundleConfiguration.swift`: reads secrets from user defaults, environment, or external secrets files.
- `KodaLogger.swift`: structured OSLog wrapper. Do not log PII.
- `KodaAnalytics.swift`: local-only telemetry shim. No third-party analytics.
- `Info.plist`: app permissions and default voice provider.
- `TeachingGuides/KodaTeacherMode.md`: this guide.

## Worker folder: `worker/`

Optional Cloudflare Worker for server-side provider keys. Normal local use does not need it.

- `worker/src/index.ts`: routes `/health`, `/chat`, `/tts`, `/transcribe-token`.
- `worker/wrangler.toml`: Cloudflare Worker config.
- `worker/package.json`: npm scripts and Wrangler dependency.

Teaching angle: explain that direct local keys are simpler for a personal desktop app; Worker mode is for deployments where keys should stay server-side.

## Scripts folder: `scripts/`

- `setup-local-secrets.sh`: creates `~/.config/koda/secrets.env` with placeholders and safe permissions.
- `doctor.sh`: verifies local prerequisites, secrets permissions, no remote credentials, no repo-local env files, and Worker health route.
- `release.sh`: inherited release helper from upstream.

## Suggested lesson sequence

1. Start at repo root: explain the map and why this is a macOS app plus optional Worker.
2. Open `README.md`: teach how a user runs it.
3. Open `AGENTS.md`: teach how Codex/Claude should behave in this repo.
4. Open `leanring-buddy/CompanionManager.swift`: teach the end-to-end pipeline.
5. Open `leanring-buddy/KodaPromptPreprocessor.swift`: teach local prompt compression and intent hints.
6. Open `leanring-buddy/AppBundleConfiguration.swift`: teach secrets/config safety.
7. Open `leanring-buddy/ClaudeAPI.swift`: teach the Anthropic call and streaming response.
8. Open `leanring-buddy/OverlayWindow.swift`: teach how the visual cursor interacts with the screen.
9. Open `worker/src/index.ts`: teach optional proxy mode and `/health`.
10. Finish with an exercise: trace one voice request from hotkey press to cursor pointing.

## Exercises

- Trace mode: ask the user to follow one request through files: `GlobalPushToTalkShortcutMonitor` → `BuddyDictationManager` → `CompanionManager` → `ClaudeAPI` → `OverlayWindow`.
- Safety mode: ask the user to find where secrets are read and verify none are logged.
- UI mode: ask the user to open the overlay code and identify how `[POINT]` coordinates become cursor movement.

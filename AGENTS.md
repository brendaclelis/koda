# KODA — Agent Instructions

`CLAUDE.md` is a symlink to this file. Treat it as the source of truth for Codex, Claude Code, Cursor, and any other coding agent that touches the repo.

## Product

KODA is a macOS menu-bar AI companion. Hold Control+Option to talk, type into the panel, or both. The active screenshot of every connected display is sent alongside the request. The model can answer in voice, in text, and by emitting `[POINT:x,y:label]` tags that move the cursor overlay to a pixel.

Teacher Mode is universal: codebase, app, document, website, design, image, workflow, diagram, or system. Do not narrow it back to code-only behavior.

## Local-first rules

- Do not hardcode API keys, Worker URLs, tokens, emails, or provider credentials.
- Runtime secrets live outside the repo: `~/.config/koda/secrets.env` or `KODA_SECRETS_FILE`.
- Single-token gateway mode uses `KODA_GATEWAY_API_KEY` plus a base URL. KODA appends `/anthropic`, `/openai`, `/gemini` per provider when a gateway base URL is set without a per-provider override.
- Never log transcripts, AI responses, emails, API keys, or screen text. `KodaAnalytics` is a local-only structured logging shim, not external analytics.
- Any service on a port must expose `/health`. The optional Worker does.

## Architecture

- App type: menu bar-only macOS app (`LSUIElement=true`).
- UI: SwiftUI with AppKit `NSPanel` bridging.
- State: `CompanionManager` is the main `@MainActor` state machine.
- Screen capture: `CompanionScreenCaptureUtility` via ScreenCaptureKit. Best-effort: missing permissions degrade to text-only requests.
- Voice input: `BuddyDictationManager` with pluggable providers. Default: Apple Speech (`VoiceTranscriptionProvider=apple`).
- Optional transcription: OpenAI or AssemblyAI from local secrets / UI.
- Prompt preprocessing: `KodaPromptPreprocessor` compresses filler words and classifies request intent locally.
- Model routing: `KodaModelRouter` chooses visual vs reasoning provider before the response request, OR honors a manual user pick from the panel menu.
- Visual route: default Gemini through `OpenAICompatibleVisionClient` and `GEMINI_BASE_URL` / `GEMINI_API_KEY` or gateway token.
- Reasoning route: default Anthropic through `ClaudeAPI` and `ANTHROPIC_BASE_URL` / `ANTHROPIC_API_KEY` or gateway token.
- OpenAI-compatible client: `OpenAICompatibleVisionClient` can target OpenAI, Gemini's OpenAI surface, or a vault-gateway-style endpoint.
- TTS: `SpeechSynthesisClientFactory` defaults to local VibeVoice Realtime, with OpenAI TTS, ElevenLabs, and macOS system fallbacks.
- Teacher Mode: `KodaTeacherMode` activates by voice, injects the active external guide from `~/.config/koda/current-teacher-guide.md` when present, and teaches one visible step at a time using `[POINT]`.
- Optional proxy: `worker/src/index.ts` supports `/chat`, `/tts`, `/transcribe-token`, and `/health`.

## Key files

| File | Purpose |
| --- | --- |
| `leanring-buddy/CompanionManager.swift` | Main state machine. Push-to-talk + text → preprocessing → screenshots → routed model → TTS → pointing pipeline. |
| `leanring-buddy/AppBundleConfiguration.swift` | Local config, gateway token, base URL, and external secrets resolution. |
| `leanring-buddy/AppBundleConfiguration+Parsing.swift` | Shared parsing helpers for external secrets and environment values. |
| `leanring-buddy/KodaModelRouter.swift` | Capability-based provider routing + user-selected provider+model overrides. |
| `leanring-buddy/KodaPromptPreprocessor.swift` | Offline prompt compression and intent hints. |
| `leanring-buddy/KodaTeacherMode.swift` | Voice-activated universal teacher mode. |
| `leanring-buddy/KodaAnalytics.swift` | Local-only structured telemetry shim. |
| `leanring-buddy/KodaLogger.swift` | OSLog structured logger. Do not pass PII. |
| `leanring-buddy/CompanionPanelView.swift` | Menu-bar panel UI: KODA wordmark, permissions, model picker, text input, API config. |
| `leanring-buddy/APIConfigView.swift` | Collapsible inline API key + base URL editor. |
| `leanring-buddy/OverlayWindow.swift` | Cursor-following K overlay, pointing animations, onboarding bubble. |
| `leanring-buddy/MenuBarPanelManager.swift` | NSStatusItem + floating NSPanel bridge. |
| `leanring-buddy/ClaudeAPI.swift` | Anthropic Messages API client with configurable base URL. |
| `leanring-buddy/OpenAICompatibleVisionClient.swift` | OpenAI-compatible streaming chat/vision client. |
| `leanring-buddy/OpenAITTSClient.swift` | OpenAI Speech / compatible gateway TTS client. |
| `leanring-buddy/SpeechSynthesisClient.swift` | TTS provider abstraction and system fallback. |
| `leanring-buddy/VibeVoiceTTSClient.swift` | Local VibeVoice Realtime websocket TTS. |
| `leanring-buddy/ElevenLabsTTSClient.swift` | Optional direct ElevenLabs TTS. |
| `leanring-buddy/BuddyTranscriptionProvider.swift` | Apple/OpenAI/AssemblyAI transcription selector. |
| `leanring-buddy/AssemblyAIStreamingTranscriptionProvider.swift` | AssemblyAI direct-key or token-proxy websocket transcription. |
| `leanring-buddy/TeachingGuides/KodaTeacherMode.md` | Bundled fallback course map. |
| `worker/src/index.ts` | Optional Cloudflare Worker proxy with `/health`. |
| `scripts/setup-local-secrets.sh` | Creates external secrets file with safe placeholders. |
| `scripts/prepare-teacher-guide.sh` | Generates an external Teacher Mode guide for any folder/repo without modifying it. |
| `scripts/install-global-teacher-cli.sh` | Installs `~/.local/bin/koda-teach` as a global guide generator. |
| `scripts/start-vibevoice-tts.sh` | Installs/runs local Microsoft VibeVoice Realtime TTS server. |
| `scripts/doctor.sh` | Local environment and leak checks. |
| `scripts/gen_icon.py` | Regenerates the K app icon set from geometry. |

## Build and run

Open `leanring-buddy.xcodeproj` in Xcode and run the `leanring-buddy` scheme. Do not use terminal `xcodebuild` for permission testing — macOS TCC grants are tied to the signed app identity and install path.

Safe parse checks:

```bash
./scripts/doctor.sh
swiftc -parse leanring-buddy/AppBundleConfiguration.swift
swiftc -parse leanring-buddy/KodaPromptPreprocessor.swift
swiftc -parse leanring-buddy/KodaModelRouter.swift
cd worker && npm run check
```

## Code quality constraints

- English only in code and commits.
- Use structured logging through `KodaLogger` or platform loggers, never bare `print()` in production code.
- No `eslint-disable`, `type: ignore`, `noqa`, or equivalent bypasses.
- Keep new Swift files under 200 lines unless there is a documented reason.
- Preserve the legacy `leanring-buddy` scheme and folder names — renaming invalidates macOS TCC permission grants.
- Do not add external analytics or hosted login flows.

## Teacher Mode behavior

Activation: `modo professor`, `me ensina isso`, `me ensina essa tela`, `me explica esse documento`, `pasta por pasta`, `teacher mode`. Exit: `sair do modo professor`, `exit teacher mode`.

In Teacher Mode, the agent must:

- use the live screenshot as ground truth;
- use the active external guide as a teaching map (read-only — do not modify the target);
- point at visible UI when possible via `[POINT:x,y:label]`;
- teach one concept or action at a time, then wait for the next push-to-talk turn.

To switch targets, run `koda-teach /path/to/folder-or-repo`. The guide is written to `~/.config/koda/current-teacher-guide.md`. Do not copy the app into the target.

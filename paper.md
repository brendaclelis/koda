# KODA: A Local-First Universal Teaching Companion

**Authors:** Brenda Lelis and local AI agents
**Version:** 2026-04-27

## Abstract

KODA is a macOS menu-bar AI companion that watches the active screen, listens via push-to-talk or accepts typed input, routes the request through a configurable provider (Anthropic, OpenAI, Gemini), speaks the response, and points a cursor overlay at any UI element the model references. It is local-first: secrets resolve from launch environment, in-app UI, or `~/.config/koda/secrets.env`; an in-app collapsible API config writes to UserDefaults; and a single vault-gateway token can back all three providers when only a base URL is set.

## Introduction

The motivation is a workstation companion that teaches whatever is currently on screen — code, an app, a document, a website, a design, an image, a diagram, a terminal session, or an operating workflow — without copying state into the target, without remote analytics, and without hidden hosted dependencies. The user owns their keys (or controls a gateway), can audit every external call, and can override provider selection at any moment from the panel.

## Related Work

- [Farza, 2026] Farza. *Clicky*. GitHub. https://github.com/farzaa/clicky — original macOS push-to-talk companion that demonstrated screen-aware voice + cursor pointing.
- [Apple, 2024] Apple. *ScreenCaptureKit Documentation*. https://developer.apple.com/documentation/screencapturekit
- [Anthropic, 2026] Anthropic. *Messages API*. https://docs.anthropic.com/
- [OpenAI, 2026] OpenAI. *Text to Speech Guide*. https://platform.openai.com/docs/guides/text-to-speech
- [Google, 2026] Google. *Gemini API OpenAI Compatibility*. https://ai.google.dev/gemini-api/docs/openai
- [Google, 2026] Google. *Gemini API Image Understanding*. https://ai.google.dev/gemini-api/docs/vision
- [Cloudflare, 2026] Cloudflare. *Workers Documentation*. https://developers.cloudflare.com/workers/
- [Microsoft, 2026] Microsoft. *VibeVoice*. https://github.com/microsoft/VibeVoice
- [Peng et al., 2026] Zhiliang Peng et al. *VIBEVOICE-ASR Technical Report*. arXiv:2601.18184. https://arxiv.org/abs/2601.18184

## Architecture

KODA is a menu-bar-only macOS app. `CompanionManager` coordinates push-to-talk, text input, transcription, prompt preprocessing, screen capture, model routing, provider calls, `[POINT]` tag parsing, cursor overlay animation, and text-to-speech. Provider keys, base URLs, gateway tokens, model defaults, voice settings, and the active Teacher Mode guide are resolved by `AppBundleConfiguration` from user defaults, launch environment, or external local files.

```mermaid
flowchart TD
  A["Push-to-talk or text"] --> B["Apple/OpenAI/AssemblyAI transcription (voice path)"]
  B --> C["KodaPromptPreprocessor"]
  A --> C
  C --> D["ScreenCaptureKit screenshots (best-effort)"]
  C --> T["Teacher Mode guide when active"]
  D --> R["KodaModelRouter"]
  T --> R
  R -->|"user pick or visual route"| G["Gemini OpenAI-compatible vision"]
  R -->|"user pick or reasoning route"| H["Claude / Anthropic"]
  R -->|"user pick"| O["OpenAI-compatible route"]
  G --> P["[POINT] parser"]
  H --> P
  O --> P
  P --> Q["K cursor overlay animation"]
  G --> S["SpeechSynthesisClient"]
  H --> S
  O --> S
  S --> V["VibeVoice, OpenAI TTS, ElevenLabs, or macOS TTS"]
```

## Implementation

1. `AppBundleConfiguration`: local secrets from `~/.config/koda/secrets.env` or `KODA_SECRETS_FILE`.
2. Gateway fallback: `KODA_GATEWAY_API_KEY` plus a base URL — KODA auto-appends `/anthropic`, `/openai`, `/gemini` when no per-provider URL override is set.
3. `KodaModelRouter`: capability routing for visual vs reasoning, with explicit manual override (`KodaModelOption`) from the panel menu.
4. `OpenAICompatibleVisionClient`: streaming chat/vision client for OpenAI, Gemini's OpenAI surface, and compatible gateways.
5. `ClaudeAPI`: Anthropic Messages API client with configurable base URL.
6. `SpeechSynthesisClient`: pluggable voice output with VibeVoice Realtime, OpenAI TTS, ElevenLabs, and macOS system TTS.
7. `KodaPromptPreprocessor`: local filler-word compression and intent classification.
8. `KodaAnalytics`: local-only structured telemetry; never captures transcripts or responses.
9. `KodaTeacherMode`: voice-activated tutor grounded in the live screenshot plus an active external guide.
10. `APIConfigView`: collapsible inline API config (gateway base URL + token plus per-provider overrides).
11. `koda-teach` CLI: reusable external guide generator for any folder, repo, document, or visible target.
12. Worker `/health` for deployable proxy mode.

## Evaluation

Static checks cover secrets hygiene (`scripts/doctor.sh`), local environment readiness, Worker route presence, Swift parsing for modified app surfaces, shell syntax, and Worker validation. Operator readiness requires opening the Xcode project, signing the app, granting macOS permissions, configuring a gateway or direct provider keys, and testing push-to-talk, text input, screen capture, routing, TTS, and pointing on the target machine.

## Future Work

- Keychain-backed settings UI for provider profiles.
- Vault-gateway profile editor with route health checks.
- VibeVoice ASR as a long-form transcription provider for meetings and walkthroughs.
- Direct document/file upload routing for large PDFs and design assets.
- Offline walkthrough engine for multi-step tasks.
- AX-tree validation before cursor movement.
- UI tests for onboarding, provider fallback, and Teacher Mode route states.

## References

See Related Work. Repository URLs and vendor documentation are cited as primary sources for upstream design lineage, platform APIs, provider routing, and voice/vision model interfaces.

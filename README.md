<p align="center">
  <img src="docs/banner.svg" alt="KODA — macOS menu-bar AI companion" width="100%"/>
</p>

<p align="center">
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-D97706.svg" alt="MIT"></a>
  <a href="#"><img src="https://img.shields.io/badge/macOS-14.2%2B-D97706.svg" alt="macOS 14.2+"></a>
  <a href="#"><img src="https://img.shields.io/badge/Swift-5.9-D97706.svg" alt="Swift 5.9"></a>
</p>

KODA is a menu-bar AI companion for macOS. Hold `⌃⌥` to talk or type into the panel — KODA captures your screen, sends the request to your chosen model (Anthropic, OpenAI, Gemini), speaks the response, and points an amber cursor at the UI element it's referring to. Local-first: no hosted login, no third-party analytics, no hardcoded keys.

## Features

- **Push-to-talk + text** — voice or typing. Accessibility, Screen Recording, and Screen Content are required for screen-aware help; Microphone is only required for voice input.
- **Pointing** — `[POINT:x,y:label]` from the model flies the cursor to that pixel.
- **Provider + model picker** in the panel: claude · sonnet 4.6, claude · opus 4.7, gpt-4o, gpt-4o-mini, gemini · 2.5 pro/flash, or `auto` capability routing.
- **Inline API config** — collapsible `api keys` section. One gateway base URL + token (auto-suffixed `/anthropic`, `/openai`, `/gemini`) or per-provider direct overrides.
- **Universal Teacher Mode** — `modo professor` becomes a one-step-at-a-time tutor over anything visible: codebase, app, document, site, image, design, workflow.
- **Voice output picker** — macOS speech by default for first-run reliability, with VibeVoice Realtime, OpenAI TTS, and ElevenLabs selectable in the panel.

## Quick Start

```bash
git clone https://github.com/brendaclelis/koda.git
cd koda
open leanring-buddy.xcodeproj
```

In Xcode: select the `leanring-buddy` scheme, set your signing team if asked, and `⌘R`. Grant Accessibility, Screen Recording, and Screen Content when prompted. Grant Microphone only if you want push-to-talk voice input. Click the K in the menu bar, expand `api keys`, paste your gateway base URL + token (or a direct provider key), and start typing or talking.

> The folder/scheme name `leanring-buddy` is intentional — renaming it invalidates macOS TCC permission grants.

## Documentation

- [`AGENTS.md`](AGENTS.md) — architecture, key files, code-quality rules, agent workflow
- [`docs/TEACHER_MODE.md`](docs/TEACHER_MODE.md) — universal teacher mode and `koda-teach` CLI
- [`docs/VIBEVOICE_TTS.md`](docs/VIBEVOICE_TTS.md) — local VibeVoice Realtime TTS server
- [`paper.md`](paper.md) — design rationale and references

## License

MIT. Portions derived from [Clicky](https://github.com/farzaa/clicky) under the MIT License; original notice preserved in [`LICENSE`](LICENSE).

# Voice output

KODA defaults to VibeVoice Realtime for local text-to-speech. It also supports OpenAI TTS, ElevenLabs, and macOS system TTS.

## ASR vs TTS boundary

- VibeVoice ASR = speech to text. It can replace AssemblyAI/OpenAI/Apple transcription paths later for long-form audio.
- VibeVoice Realtime = text to speech. This replaces ElevenLabs in the current KODA response path.
- OpenAI TTS = hosted text to speech. This is useful when the local VibeVoice server is not running or when GPT voice quality/control is preferred.

## Start local VibeVoice Realtime

```bash
cd $KODA_HOME
./scripts/start-vibevoice-tts.sh
```

Optional env overrides:

```env
KODA_VIBEVOICE_DIR=$HOME/.local/share/koda/VibeVoice
KODA_VIBEVOICE_MODEL=microsoft/VibeVoice-Realtime-0.5B
KODA_VIBEVOICE_HOST=127.0.0.1
KODA_VIBEVOICE_PORT=3000
```

The script clones `microsoft/VibeVoice` into `~/.local/share/koda/VibeVoice`, creates a virtualenv, installs `.[streamingtts]`, and runs the realtime websocket server.

## Configure KODA for VibeVoice

`~/.config/koda/secrets.env`:

```env
TTS_PROVIDER=vibevoice
VIBEVOICE_TTS_BASE_URL=http://127.0.0.1:3000
VIBEVOICE_TTS_VOICE=en-Carter_man
VIBEVOICE_TTS_CFG=1.5
VIBEVOICE_TTS_STEPS=5
```

## Configure KODA for OpenAI TTS

```env
TTS_PROVIDER=openai
OPENAI_API_KEY=...
# or gateway mode:
KODA_GATEWAY_API_KEY=...
OPENAI_BASE_URL=https://your-gateway.example/openai/v1

OPENAI_TTS_MODEL=gpt-4o-mini-tts
OPENAI_TTS_VOICE=coral
```

## Fallbacks

ElevenLabs:

```env
TTS_PROVIDER=elevenlabs
ELEVENLABS_API_KEY=...
ELEVENLABS_VOICE_ID=...
```

macOS built-in voice:

```env
TTS_PROVIDER=system
```

## Current limitation

VibeVoice Realtime is primarily English and single-speaker. Portuguese voices exist as experimental presets, but upstream docs say non-English output is not extensively tested. Code, formulas, and unusual symbols should be normalized before TTS.

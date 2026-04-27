#!/usr/bin/env bash
set -euo pipefail

secrets_dir="${HOME}/.config/koda"
secrets_file="${KODA_SECRETS_FILE:-${secrets_dir}/secrets.env}"

mkdir -p "$(dirname "$secrets_file")"
chmod 700 "$(dirname "$secrets_file")"

ensure_key() {
  local key="$1"
  local default_value="$2"
  if ! grep -qE "^${key}=" "$secrets_file"; then
    printf '%s=%s\n' "$key" "$default_value" >> "$secrets_file"
  fi
}

if [[ -f "$secrets_file" ]]; then
  ensure_key "KODA_GATEWAY_API_KEY" ""
  ensure_key "OPENAI_BASE_URL" ""
  ensure_key "ANTHROPIC_BASE_URL" ""
  ensure_key "GEMINI_BASE_URL" ""
  ensure_key "KODA_TEACHER_MODEL_ROUTING" "true"
  ensure_key "KODA_TEACHER_VISUAL_PROVIDER" "google"
  ensure_key "KODA_TEACHER_VISUAL_MODEL" "gemini-2.5-flash"
  ensure_key "KODA_TEACHER_REASONING_PROVIDER" "anthropic"
  ensure_key "KODA_TEACHER_REASONING_MODEL" "claude-sonnet-4-6"
  ensure_key "OPENAI_TTS_MODEL" "gpt-4o-mini-tts"
  ensure_key "OPENAI_TTS_VOICE" "coral"
  echo "exists/updated: $secrets_file"
  chmod 600 "$secrets_file"
  exit 0
fi

cat > "$secrets_file" <<'SECRETS'
# KODA local secrets. Keep this file outside the repository.
# The macOS app reads this file at launch.

# Required for Claude screen-aware responses.
ANTHROPIC_API_KEY=

# Optional single-token gateway mode. Mirrors Hive/vault-gateway style routing.
# If set, provider-specific keys can stay empty.
KODA_GATEWAY_API_KEY=
OPENAI_BASE_URL=
ANTHROPIC_BASE_URL=
GEMINI_BASE_URL=

# Universal Teacher Mode model routing.
KODA_TEACHER_MODEL_ROUTING=true
KODA_TEACHER_VISUAL_PROVIDER=google
KODA_TEACHER_VISUAL_MODEL=gemini-2.5-flash
KODA_TEACHER_REASONING_PROVIDER=anthropic
KODA_TEACHER_REASONING_MODEL=claude-sonnet-4-6

# Optional. Used if VoiceTranscriptionProvider/OpenAI is selected.
OPENAI_API_KEY=

# Optional. Used if VoiceTranscriptionProvider/AssemblyAI is selected.
ASSEMBLYAI_API_KEY=

# Text-to-speech provider: vibevoice, openai, elevenlabs, or system.
# Default is vibevoice. Start the local VibeVoice server before using it.
TTS_PROVIDER=vibevoice
VIBEVOICE_TTS_BASE_URL=http://127.0.0.1:3000
VIBEVOICE_TTS_VOICE=en-Carter_man
VIBEVOICE_TTS_CFG=1.5
VIBEVOICE_TTS_STEPS=5
OPENAI_TTS_MODEL=gpt-4o-mini-tts
OPENAI_TTS_VOICE=coral

# Optional. Used only if TTS_PROVIDER=elevenlabs.
ELEVENLABS_API_KEY=
ELEVENLABS_VOICE_ID=kPzsL2i3teMYv0FxEYQ6

# Defaults to Apple Speech for on-device transcription.
VOICE_TRANSCRIPTION_PROVIDER=apple

# Optional Worker mode. Only set if you deploy worker/.
# # ASSEMBLYAI_TOKEN_PROXY_URL=http://localhost:8787/transcribe-token
SECRETS

chmod 600 "$secrets_file"
echo "created: $secrets_file"
echo "edit it with your keys before launching the app"

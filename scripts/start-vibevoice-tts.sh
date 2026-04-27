#!/usr/bin/env bash
set -euo pipefail

repo_dir="${KODA_VIBEVOICE_REPO_DIR:-${HOME}/.local/share/koda/VibeVoice}"
venv_dir="${KODA_VIBEVOICE_VENV_DIR:-${repo_dir}/.venv}"
port="${KODA_VIBEVOICE_PORT:-3000}"
device="${KODA_VIBEVOICE_DEVICE:-mps}"
model_path="${KODA_VIBEVOICE_MODEL:-microsoft/VibeVoice-Realtime-0.5B}"
voice_preset="${VIBEVOICE_TTS_VOICE:-en-Carter_man}"

mkdir -p "$(dirname "$repo_dir")"

if [[ ! -d "$repo_dir/.git" ]]; then
  git clone --depth 1 https://github.com/microsoft/VibeVoice.git "$repo_dir"
fi

python3 -m venv "$venv_dir"
"$venv_dir/bin/python" -m pip install --upgrade pip
(
  cd "$repo_dir"
  "$venv_dir/bin/python" -m pip install -e '.[streamingtts]'
)

printf 'starting VibeVoice Realtime TTS on http://127.0.0.1:%s\n' "$port"
printf 'model=%s device=%s voice=%s\n' "$model_path" "$device" "$voice_preset"

cd "$repo_dir"
VOICE_PRESET="$voice_preset" exec "$venv_dir/bin/python" \
  demo/vibevoice_realtime_demo.py \
  --model_path "$model_path" \
  --device "$device" \
  --port "$port"

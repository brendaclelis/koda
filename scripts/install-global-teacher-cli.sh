#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bin_dir="${HOME}/.local/bin"
mkdir -p "$bin_dir"
ln -sf "${repo_root}/scripts/prepare-teacher-guide.sh" "${bin_dir}/koda-teach"
printf 'installed: %s/koda-teach -> %s/scripts/prepare-teacher-guide.sh\n' "$bin_dir" "$repo_root"
printf 'if needed, add this to your shell profile: export PATH="$HOME/.local/bin:$PATH"\n'

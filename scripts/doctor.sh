#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
secrets_file="${KODA_SECRETS_FILE:-${HOME}/.config/koda/secrets.env}"
status=0

check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf 'ok   %s\n' "$name"
  else
    printf 'fail %s\n' "$name"
    status=1
  fi
}

check "xcode installed" xcodebuild -version
check "node installed" node --version
check "npm installed" npm --version
check "secrets file exists" test -f "$secrets_file"
check "secrets file private" bash -c '[[ "$(stat -f %Lp "$0")" == "600" ]]' "$secrets_file"
check "no embedded credentials in git remotes" bash -c '! git -C "$0" remote -v | grep -E "://[^[:space:]/@:]+:[^[:space:]@]+@"' "$repo_root"
check "no repo-local env files" bash -c '! find "$0" -maxdepth 3 \( -name .env -o -name .env.local -o -name .dev.vars \) -type f | grep .' "$repo_root"
check "worker has health route" grep -q '"/health"' "$repo_root/worker/src/index.ts"

exit "$status"

#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
usage: koda-teach /path/to/folder-or-repo

Generates a local Teacher Mode guide for any folder/repository and makes it the
active KODA teaching target. It does not write into the target path.
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 2
fi

input_path="$1"
if [[ ! -d "$input_path" ]]; then
  echo "error: not a directory: $input_path" >&2
  exit 1
fi

target_root="$(git -C "$input_path" rev-parse --show-toplevel 2>/dev/null || (cd "$input_path" && pwd))"
target_name="$(basename "$target_root")"
config_dir="${KODA_CONFIG_DIR:-${HOME}/.config/koda}"
guides_dir="${config_dir}/teaching-guides"
safe_name="$(printf '%s' "$target_name" | tr -cs 'A-Za-z0-9._-' '-')"
target_hash="$(printf '%s' "$target_root" | shasum -a 256 | awk '{print substr($1,1,12)}')"
guide_file="${guides_dir}/${safe_name}-${target_hash}.md"
current_file="${config_dir}/current-teacher-guide.md"
state_file="${config_dir}/current-teacher-target.env"
legacy_state_file="${config_dir}/current-teacher-repo.env"

mkdir -p "$guides_dir"
chmod 700 "$config_dir" "$guides_dir"

git_branch="$(git -C "$target_root" branch --show-current 2>/dev/null || true)"
git_head="$(git -C "$target_root" rev-parse --short HEAD 2>/dev/null || true)"
remote_origin="$(git -C "$target_root" remote get-url origin 2>/dev/null || true)"

redact_remote() {
  sed -E 's#://([^/@:]+):([^/@]+)@#://***:***@#g'
}

write_tree() {
  find "$target_root" -maxdepth 3 \
    \( -path '*/.git' -o -path '*/node_modules' -o -path '*/.venv' -o -path '*/venv' -o -path '*/dist' -o -path '*/build' -o -path '*/.next' -o -path '*/DerivedData' \) -prune \
    -o -type f -print \
    | sed "s#^${target_root}/##" \
    | { grep -Ev '(^|/)(\.env|\.env\.|.*secret.*|.*token.*|.*credential.*|package-lock\.json|pnpm-lock\.yaml|yarn\.lock)$' || true; } \
    | sort \
    | awk 'NR <= 240'
}

write_manifest_excerpt() {
  local relative_path="$1"
  local file_path="${target_root}/${relative_path}"
  [[ -f "$file_path" ]] || return 0
  printf '\n## Excerpt: `%s`\n\n```text\n' "$relative_path"
  sed -n '1,120p' "$file_path" | sed -E 's/(api[_-]?key|token|secret|password)([[:space:]]*[:=][[:space:]]*)[^[:space:]"'\'']+/\1\2[REDACTED]/Ig'
  printf '\n```\n'
}

{
  printf '# Teacher Guide: %s\n\n' "$target_name"
  printf 'Generated: %s\n\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  printf 'Target path: `%s`\n\n' "$target_root"
  [[ -n "$git_branch" ]] && printf 'Git branch: `%s`\n\n' "$git_branch"
  [[ -n "$git_head" ]] && printf 'Git HEAD: `%s`\n\n' "$git_head"
  [[ -n "$remote_origin" ]] && printf 'Origin remote: `%s`\n\n' "$(printf '%s' "$remote_origin" | redact_remote)"

  cat <<'GUIDE'
## Teaching contract

- This guide is a map, not live proof of file contents.
- Use the screenshot as the current source of truth.
- If a file/folder is visible, point at it and explain that visible context.
- If the next file is not visible, point at the editor/sidebar/terminal control that gets the user there.
- Teach one step at a time: purpose, flow, risk, tiny exercise.
- Do not claim exact line contents unless the user has the file visible or Codex/Claude has filesystem access in that repo.
- If the target is not code, adapt: teach the visible app, document, design, image, workflow, or system instead of forcing code structure.

## Suggested first lesson

1. Identify the target in the visible editor, app, document viewer, or terminal.
2. Explain the top-level map below.
3. Ask the user to open the first high-signal file.
4. Stop after one concrete next action.

## Top-level / depth-3 file map

```text
GUIDE
  write_tree
  printf '```\n'

  for manifest in \
    README.md AGENTS.md CLAUDE.md package.json pyproject.toml Cargo.toml go.mod pom.xml build.gradle settings.gradle Makefile justfile docker-compose.yml; do
    write_manifest_excerpt "$manifest"
  done
} > "$guide_file"

cp "$guide_file" "$current_file"
cat > "$state_file" <<STATE
KODA_TEACHER_TARGET_PATH=${target_root}
KODA_TEACHER_REPO_PATH=${target_root}
KODA_TEACHER_GUIDE_FILE=${current_file}
STATE
cp "$state_file" "$legacy_state_file"
chmod 600 "$guide_file" "$current_file" "$state_file" "$legacy_state_file"

printf 'active teaching target: %s\n' "$target_root"
printf 'active guide: %s\n' "$current_file"
printf 'now open the target and say: modo professor, me ensina isso passo a passo\n'

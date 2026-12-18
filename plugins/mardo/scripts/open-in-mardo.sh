#!/usr/bin/env bash
# Claude Code PostToolUse hook for Mardo (macOS).
# Opens Markdown files written or edited by Claude Code in Mardo once per
# session, then lets Mardo's Follow Live Edits update the open window without
# repeatedly stealing focus from Terminal.
#
# Modes via MARDO_CLAUDE_AUTO_OPEN:
#   all    (default) Open any local Markdown file once per session (skips build/vendor dirs)
#   plans            Open only plan/spec/agent files (PLAN.md, CLAUDE.md, AGENTS.md, etc.)
#   always           Hand off every Markdown save to Mardo (no per-session deduplication)
#   off              Disable auto-open while keeping MCP tools and /mardo-review active

set -euo pipefail

mode="${MARDO_CLAUDE_AUTO_OPEN:-all}"
mode_lower="$(printf '%s' "$mode" | tr '[:upper:]' '[:lower:]')"
case "$mode_lower" in
  off|0|false|no|none) exit 0 ;;
  all|plans|always) ;;
  *) mode_lower="all" ;;
esac

# macOS only (allow test harness override via MARDO_CLAUDE_FORCE_OS)
os_name="${MARDO_CLAUDE_FORCE_OS:-$(uname -s)}"
[[ "$os_name" == "Darwin" ]] || exit 0

# Locate the mardo CLI silently (never interrupt Claude Code if Mardo is not installed)
mardo_bin="${MARDO_CLI_BIN:-}"
if [[ -z "$mardo_bin" ]]; then
  if command -v mardo >/dev/null 2>&1; then
    mardo_bin="$(command -v mardo)"
  elif [[ -x "/Applications/Mardo.app/Contents/Helpers/mardo" ]]; then
    mardo_bin="/Applications/Mardo.app/Contents/Helpers/mardo"
  else
    exit 0
  fi
fi

# Read PostToolUse JSON payload from stdin
payload="$(cat || true)"
[[ -n "$payload" ]] || exit 0

# Extract file_path and session_id using jq or node (zero external installs)
extract_fields() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '[(.tool_input.file_path // ""), (.session_id // "default")] | @tsv' 2>/dev/null || true
  elif command -v node >/dev/null 2>&1; then
    printf '%s' "$payload" | node -e '
      const fs = require("node:fs");
      try {
        const data = JSON.parse(fs.readFileSync(0, "utf8"));
        const p = (data && data.tool_input && typeof data.tool_input.file_path === "string") ? data.tool_input.file_path : "";
        const s = (data && typeof data.session_id === "string" && data.session_id) ? data.session_id : "default";
        process.stdout.write(p + "\t" + s);
      } catch {}
    ' 2>/dev/null || true
  fi
}

fields="$(extract_fields)"
[[ -n "$fields" ]] || exit 0

file_path="${fields%%$'\t'*}"
session_id="${fields#*$'\t'}"
[[ -n "$file_path" && -f "$file_path" ]] || exit 0

# Match Mardo's Markdown file extensions (case-insensitive)
base_name="$(basename "$file_path")"
base_lower="$(printf '%s' "$base_name" | tr '[:upper:]' '[:lower:]')"
case "$base_lower" in
  *.md|*.markdown|*.mdown|*.mkd|*.mkdn|*.mdwn|*.mkdown|*.markdn|*.mdx|*.mdc|*.qmd|*.rmd|*.mdtext|*.mdtxt|*.mmd) ;;
  *) exit 0 ;;
esac

# Skip noisy generated/dependency directories (still allow ~/.claude/plans/)
case "$file_path" in
  */.git/*|*/node_modules/*|*/.venv/*|*/venv/*|*/vendor/*|*/dist/*|*/build/*|*/target/*)
    exit 0
    ;;
esac

# In plans mode, open only plan, spec, todo, and agent instruction documents
if [[ "$mode_lower" == "plans" ]]; then
  case "$file_path" in
    */.claude/plans/*) ;;
    *)
      case "$base_lower" in
        *plan*|*spec*|*design*|*architecture*|claude.md|agents.md|todo.md|readme.md) ;;
        *) exit 0 ;;
      esac
      ;;
  esac
fi

# Resolve canonical path so relative/symlink variants deduplicate cleanly
canonical_path="$file_path"
if resolved="$(cd "$(dirname "$file_path")" 2>/dev/null && printf '%s/%s' "$(pwd -P)" "$base_name")"; then
  canonical_path="$resolved"
fi

# Open once per Claude Code session unless MARDO_CLAUDE_AUTO_OPEN=always
if [[ "$mode_lower" != "always" ]]; then
  safe_session="$(printf '%s' "${session_id:-default}" | tr -cd 'A-Za-z0-9._-')"
  [[ -n "$safe_session" ]] || safe_session="default"
  state_dir="${MARDO_CLAUDE_STATE_DIR:-${TMPDIR:-/tmp}/mardo-claude-code}"
  mkdir -p "$state_dir" 2>/dev/null || true
  chmod 700 "$state_dir" 2>/dev/null || true
  stamp_file="$state_dir/session-${safe_session}.log"
  if [[ -f "$stamp_file" ]] && grep -Fqx -- "$canonical_path" "$stamp_file" 2>/dev/null; then
    exit 0
  fi
  printf '%s\n' "$canonical_path" >> "$stamp_file" 2>/dev/null || true
fi

# Hand off to Mardo (mardo returns immediately; never background with &)
"$mardo_bin" "$canonical_path" >/dev/null 2>&1 || true
exit 0

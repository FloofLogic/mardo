#!/usr/bin/env bash
# Google Antigravity (agy) PostToolUse hook for Mardo (macOS).
# Reads Antigravity camelCase PostToolUse JSON from stdin, opens newly written
# Markdown files in Mardo once per conversation, lets Follow Live Edits handle
# subsequent updates without stealing focus, and always returns `{}` on stdout.
#
# Modes via MARDO_AGENT_AUTO_OPEN (fallback MARDO_CLAUDE_AUTO_OPEN):
#   all    (default) Open any local Markdown file once per conversation
#   plans            Open only plan/spec/design/agent Markdown documents
#   always           Hand off every Markdown save to Mardo
#   off              Disable auto-open while keeping MCP tools and mardo-review active

set -euo pipefail

finish() {
  printf '{}\n'
  exit 0
}

mode="${MARDO_AGENT_AUTO_OPEN:-${MARDO_CLAUDE_AUTO_OPEN:-all}}"
mode_lower="$(printf '%s' "$mode" | tr '[:upper:]' '[:lower:]')"
case "$mode_lower" in
  off|0|false|no|none) finish ;;
  all|plans|always) ;;
  *) mode_lower="all" ;;
esac

os_name="${MARDO_AGENT_FORCE_OS:-$(uname -s)}"
[[ "$os_name" == "Darwin" ]] || finish

mardo_bin="${MARDO_CLI_BIN:-}"
if [[ -z "$mardo_bin" ]]; then
  if command -v mardo >/dev/null 2>&1; then
    mardo_bin="$(command -v mardo)"
  elif [[ -x "/Applications/Mardo.app/Contents/Helpers/mardo" ]]; then
    mardo_bin="/Applications/Mardo.app/Contents/Helpers/mardo"
  else
    finish
  fi
fi

payload="$(cat || true)"
[[ -n "$payload" ]] || finish

# Extract toolCall.args.Path (or TargetFile), error, and conversationId
extract_fields() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '[(.toolCall.args.Path // .toolCall.args.TargetFile // ""), (.conversationId // "default"), (.error // "")] | @tsv' 2>/dev/null || true
  elif command -v node >/dev/null 2>&1; then
    printf '%s' "$payload" | node -e '
      const fs = require("node:fs");
      try {
        const d = JSON.parse(fs.readFileSync(0, "utf8"));
        const args = (d && d.toolCall && d.toolCall.args) || {};
        const p = typeof args.Path === "string" ? args.Path : (typeof args.TargetFile === "string" ? args.TargetFile : "");
        const c = (d && typeof d.conversationId === "string" && d.conversationId) ? d.conversationId : "default";
        const e = (d && typeof d.error === "string") ? d.error : "";
        process.stdout.write(p + "\t" + c + "\t" + e);
      } catch {}
    ' 2>/dev/null || true
  fi
}

fields="$(extract_fields)"
[[ -n "$fields" ]] || finish

IFS=$'\t' read -r file_path conv_id tool_error <<< "$fields"
[[ -z "$tool_error" && -n "$file_path" && -f "$file_path" ]] || finish

base_name="$(basename "$file_path")"
base_lower="$(printf '%s' "$base_name" | tr '[:upper:]' '[:lower:]')"
case "$base_lower" in
  *.md|*.markdown|*.mdown|*.mkd|*.mkdn|*.mdwn|*.mkdown|*.markdn|*.mdx|*.mdc|*.qmd|*.rmd|*.mdtext|*.mdtxt|*.mmd) ;;
  *) finish ;;
esac

case "$file_path" in
  */.git/*|*/node_modules/*|*/.venv/*|*/venv/*|*/vendor/*|*/dist/*|*/build/*|*/target/*)
    finish
    ;;
esac

if [[ "$mode_lower" == "plans" ]]; then
  case "$base_lower" in
    *plan*|*spec*|*design*|*architecture*|claude.md|agents.md|gemini.md|todo.md|readme.md) ;;
    *) finish ;;
  esac
fi

canonical_path="$file_path"
if resolved="$(cd "$(dirname "$file_path")" 2>/dev/null && printf '%s/%s' "$(pwd -P)" "$base_name")"; then
  canonical_path="$resolved"
fi

if [[ "$mode_lower" != "always" ]]; then
  safe_conv="$(printf '%s' "${conv_id:-default}" | tr -cd 'A-Za-z0-9._-')"
  [[ -n "$safe_conv" ]] || safe_conv="default"
  state_dir="${MARDO_AGENT_STATE_DIR:-${TMPDIR:-/tmp}/mardo-agy-hook}"
  mkdir -p "$state_dir" 2>/dev/null || true
  chmod 700 "$state_dir" 2>/dev/null || true
  stamp_file="$state_dir/conv-${safe_conv}.log"
  if [[ -f "$stamp_file" ]] && grep -Fqx -- "$canonical_path" "$stamp_file" 2>/dev/null; then
    finish
  fi
  printf '%s\n' "$canonical_path" >> "$stamp_file" 2>/dev/null || true
fi

"$mardo_bin" "$canonical_path" >/dev/null 2>&1 || true
finish

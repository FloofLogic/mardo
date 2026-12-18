#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd -P)"
claude_hook="$repo_root/plugins/mardo/scripts/open-in-mardo.sh"
agy_hook="$repo_root/plugins/mardo-antigravity/scripts/open-in-mardo-agy.sh"

scratch="$(mktemp -d "${TMPDIR:-/tmp}/mardo-agent-hooks-test.XXXXXX")"
trap 'rm -rf "$scratch"' EXIT

stub_log="$scratch/mardo-invocations.log"
stub_mardo="$scratch/stub-mardo"
cat > "$stub_mardo" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$stub_log"
EOF
chmod +x "$stub_mardo" "$claude_hook" "$agy_hook"

work="$scratch/project"
mkdir -p "$work/node_modules/pkg" "$work/.claude/plans" "$work/docs"
printf '# Plan\n' > "$work/PLAN.md"
printf '# Notes\n' > "$work/docs/notes.md"
printf '# Dep\n' > "$work/node_modules/pkg/README.md"
printf '# Claude Plan\n' > "$work/.claude/plans/2026-plan.md"
printf 'console.log(1);\n' > "$work/index.js"

pass_count=0
assert_lines() {
  local label="$1" expected="$2"
  local actual=0
  if [[ -f "$stub_log" ]]; then
    actual="$(wc -l < "$stub_log" | tr -d '[:space:]')"
  fi
  if [[ "$actual" != "$expected" ]]; then
    printf 'FAIL: %s (expected %s invocation(s), got %s)\n' "$label" "$expected" "$actual" >&2
    [[ -f "$stub_log" ]] && cat "$stub_log" >&2
    exit 1
  fi
  pass_count=$((pass_count + 1))
  printf 'PASS: %s\n' "$label"
}

run_claude() {
  local mode="$1" session="$2" file="$3" os="${4:-Darwin}"
  printf '{"session_id":"%s","tool_name":"Write","tool_input":{"file_path":"%s"}}\n' "$session" "$file" \
    | MARDO_CLAUDE_AUTO_OPEN="$mode" \
      MARDO_CLAUDE_FORCE_OS="$os" \
      MARDO_CLI_BIN="$stub_mardo" \
      MARDO_CLAUDE_STATE_DIR="$scratch/claude-state" \
      "$claude_hook"
}

run_agy() {
  local mode="$1" conv="$2" file="$3" err="${4:-}" os="${5:-Darwin}"
  local out
  out="$(printf '{"conversationId":"%s","toolCall":{"name":"write_file","args":{"Path":"%s"}},"error":"%s"}\n' "$conv" "$file" "$err" \
    | MARDO_AGENT_AUTO_OPEN="$mode" \
      MARDO_AGENT_FORCE_OS="$os" \
      MARDO_CLI_BIN="$stub_mardo" \
      MARDO_AGENT_STATE_DIR="$scratch/agy-state" \
      "$agy_hook")"
  if [[ "$out" != "{}" ]]; then
    printf 'FAIL: agy hook stdout must be {}, got %s\n' "$out" >&2
    exit 1
  fi
}

# Claude Code hook checks
run_claude "all" "sess-1" "$work/PLAN.md"
run_claude "all" "sess-1" "$work/PLAN.md"
assert_lines "claude: all mode opens PLAN.md once and deduplicates repeat saves" 1
run_claude "all" "sess-1" "$work/docs/notes.md"
assert_lines "claude: all mode opens second distinct Markdown file" 2
run_claude "all" "sess-1" "$work/index.js"
assert_lines "claude: non-Markdown file ignored" 2
run_claude "all" "sess-1" "$work/node_modules/pkg/README.md"
assert_lines "claude: node_modules Markdown file ignored" 2
run_claude "all" "sess-1" "$work/.claude/plans/2026-plan.md"
assert_lines "claude: .claude/plans Markdown file allowed" 3
run_claude "plans" "sess-2" "$work/docs/notes.md"
assert_lines "claude: plans mode ignores non-plan notes.md" 3
run_claude "plans" "sess-2" "$work/PLAN.md"
assert_lines "claude: plans mode opens PLAN.md" 4
run_claude "always" "sess-2" "$work/PLAN.md"
run_claude "always" "sess-2" "$work/PLAN.md"
assert_lines "claude: always mode disables deduplication" 6
run_claude "off" "sess-3" "$work/PLAN.md"
assert_lines "claude: off mode disables auto-open" 6
run_claude "all" "sess-4" "$work/PLAN.md" "Linux"
assert_lines "claude: non-macOS exits silently" 6

# Antigravity (agy) hook checks
run_agy "all" "conv-1" "$work/PLAN.md"
run_agy "all" "conv-1" "$work/PLAN.md"
assert_lines "agy: all mode opens PLAN.md once and deduplicates repeat saves (stdout={})" 7
run_agy "all" "conv-1" "$work/docs/notes.md" "write failed"
assert_lines "agy: errored toolCall is skipped cleanly" 7
run_agy "all" "conv-1" "$work/index.js"
assert_lines "agy: non-Markdown file ignored" 7
run_agy "plans" "conv-2" "$work/docs/notes.md"
assert_lines "agy: plans mode ignores non-plan notes.md" 7
run_agy "plans" "conv-2" "$work/PLAN.md"
assert_lines "agy: plans mode opens PLAN.md" 8
run_agy "off" "conv-3" "$work/PLAN.md"
assert_lines "agy: off mode disables auto-open" 8
run_agy "all" "conv-4" "$work/PLAN.md" "" "Linux"
assert_lines "agy: non-macOS exits silently" 8

printf '\nAll %d Claude Code + Antigravity hook tests passed.\n' "$pass_count"

# Mardo Agent Plugin (Claude Code & OpenAI Codex)

Official Claude Code and OpenAI Codex plugin for [Mardo](https://mardo.app/), the native macOS Markdown viewer and free Finder Quick Look extension built by [Floof Logic](https://flooflogic.com/) on MarkEngineV3.

## Install

### Claude Code

```bash
/plugin install mardo --marketplace FloofLogic/mardo
```

### OpenAI Codex CLI

```bash
codex plugin marketplace add FloofLogic/mardo
codex plugin add mardo@flooflogic
```

Or add the MCP server directly without the plugin:

```bash
codex mcp add mardo -- mardo mcp
```

## Requirements

- macOS 14 Sonoma or later
- [Mardo](https://mardo.app/) installed with the `mardo` CLI available:

```bash
brew install --cask flooflogic/tap/mardo
```

If you installed Mardo via the direct DMG instead of Homebrew, open **Mardo → Help → Command-Line Tool…** once to link `mardo`.

## What Is Included

1. **Local stdio MCP server (`.mcp.json`):** Connects your coding agent directly to `mardo mcp` with no network port, no cloud account, and no background daemon (`open_in_mardo`, `read_selection`, plugin manual tools, and Mardo Pro multi-format export tools).
2. **`mardo-review` skill (`skills/mardo-review/SKILL.md`):** Guides your agent through opening a Markdown plan or spec in Mardo, letting you read and highlight passages, and reading back only your selection via `read_selection`.
3. **Focus-friendly Claude Code `PostToolUse` hook (`hooks/hooks.json`):** Automatically opens Markdown files written or edited by Claude Code once per session, then lets Mardo's **Follow Live Edits** and **Timewarp (`Cmd-Y`)** handle follow-up edits without stealing focus from Terminal. Control via `MARDO_CLAUDE_AUTO_OPEN=all|plans|always|off`.

## Links

- AI coding workflow: https://mardo.app/claude-code/
- Local MCP documentation: https://mardo.app/mcp/
- Free Finder Quick Look: https://mardo.app/quicklook/
- Plugin catalog: https://mardo.app/plugins/
- Issue tracker: https://github.com/FloofLogic/mardo

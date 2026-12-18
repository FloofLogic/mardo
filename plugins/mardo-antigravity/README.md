# Mardo Plugin for Google Antigravity (agy)

Official native Google Antigravity (`agy`) plugin for [Mardo](https://mardo.app/), the native macOS Markdown viewer and free Finder Quick Look extension built by [Floof Logic](https://flooflogic.com/) on MarkEngineV3.

## Install

```bash
agy plugin install https://github.com/FloofLogic/mardo/tree/main/plugins/mardo-antigravity
```

## Requirements

- macOS 14 Sonoma or later
- [Mardo](https://mardo.app/) installed with the `mardo` CLI available:

```bash
brew install --cask flooflogic/tap/mardo
```

## What Is Included

1. **Local stdio MCP (`mcp_config.json`):** Connects Antigravity directly to `mardo mcp` (`open_in_mardo`, `read_selection`, plugin manual tools, and Mardo Pro multi-format export tools).
2. **Focus-friendly `PostToolUse` hook (`hooks.json`):** Opens Markdown files written or edited via `write_file` / `edit_file` once per conversation, then lets Mardo's **Follow Live Edits** and **Timewarp (`Cmd-Y`)** update the open window without stealing focus. Control with `MARDO_AGENT_AUTO_OPEN=all|plans|always|off`.
3. **`mardo-review` skill (`skills/mardo-review/SKILL.md`):** Guides the live plan review and `read_selection` loop in Mardo.

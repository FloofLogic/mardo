---
name: mardo-review
description: Open a Markdown plan, spec, or document in Mardo on macOS for live reading and scoped selection review using Mardo's local stdio MCP tools.
---

# Review Markdown Live in Mardo

Use Mardo's local stdio MCP server (`mardo`) to run a tight, focused review loop on local Markdown files (`PLAN.md`, `AGENTS.md`, `GEMINI.md`, architecture specs, or documentation).

## Workflow

1. **Open the document in Mardo:**
   - Call `open_in_mardo` with an absolute file path.
   - Pass optional `line`, `end_line`, or `heading` when directing the user to a specific section.
2. **Tell the user what is ready:**
   - Mention that the file is open in Mardo.
   - Remind them they can scrub recent disk states with **Timewarp (`Cmd-Y`)** and highlight any passage they want to revise or discuss.
3. **Read only what the user highlights:**
   - When the user asks about their highlighted section or says they selected text in Mardo, call `read_selection`.
   - `read_selection` returns only the exact text highlighted in the frontmost Mardo window along with its path and 1-based line range.
4. **Edit on disk normally:**
   - Apply edits directly to the Markdown file on disk as usual.
   - Do not ask the user to reload, close, or save first. Mardo's **Follow Live Edits** adopts external saves automatically while keeping non-overlapping local edits intact and surfacing a side-by-side Conflict view if changes collide.
5. **Extending Mardo (when asked):**
   - If the user wants a custom Mardo plugin, call `search_plugins` first to check existing plugins, or `read_plugin_manual` to inspect Mardo's sectioned Plugin API manual without loading the whole document at once.

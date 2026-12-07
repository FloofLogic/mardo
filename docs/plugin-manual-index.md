# Mardo Plugin API v1 — AI Index

Generated from `plugin-manual.md` (326 lines, ~9304 tokens). Load only the sections needed for your task instead of the full manual.

## Always-true rules (API v1)

- Folder of `plugin.json` + JS (no SDK/build); `"api": 1`, explicit `scope` (`"editor"` or `"app"`), `permissions` array, and `documents` globs (editor scope only).
- `onLoad({mardo, doc, settings})` is synchronous; use `on.ready` for async init; closures are ephemeral (use `mardo.storage` for persistence).
- `onRender()` is synchronous (< 1 ms) and returns a strict array of `{id, kind, at, ...}` items (`[]` clears; **no falsy elements**) or explicit `false` to retain.
- Document offsets are **UTF-16 integers** with zero silent clamping (invalid bounds throw `invalid`); files `> 16 MiB` skip editor plugins.
- Prefer zero-WebKit `text`/`style`/`complete`/`ghost`/`picker`/`menu`; use `html` only when rich UI is needed; no top-level `Plugins` menu (**Settings → Plugins** only).
- For scrollable/interactive `html` views, use a read-only `requestAnimationFrame` dirty-bit game loop over a fixed recycled `translate3d` slot pool (0 DOM churn on scroll) and `mardo.previewFile` for live browsing (`mardo.openFile` only for edit intent).
- One killable JS worker per plugin; third-party/AI plugins run at user's own risk.

## Sections by task and tag

| Section | Lines | ~Tokens | Use when building… | Tags |
| --- | --- | ---: | --- | --- |
| `quickstart` | [L18–L63](plugin-manual.md#L18-L63) | 326 | build first plugin, starter boilerplate, install and test locally | `quickstart, starter, hello-world, setup, install, hot-reload, cli, mcp, manual` |
| `lifecycle` | [L65–L77](plugin-manual.md#L65-L77) | 357 | onLoad, onRender, onUnload, editor vs app scope, state persistence, alarms | `lifecycle, onload, onrender, onunload, scope, editor, app, closures, ready, alarm` |
| `manifest` | [L79–L100](plugin-manual.md#L79-L100) | 428 | write plugin.json, declare commands, add plugin settings, store API key secret in keychain, configure permissions | `manifest, plugin.json, permissions, settings, secret, keychain, api-key, commands, shortcut, documents, minmardo` |
| `events` | [L102–L141](plugin-manual.md#L102-L141) | 1008 | handle typing, pause, on.save, beforeSave, paste, drop, file watcher, clicks, pickers, async races | `events, on, ready, change, pause, beforesave, on.save, paste, drop, watcher, command, click, message, pick, query, menu, dismiss, alarm, execoutput, execexit, async` |
| `doc` | [L143–L170](plugin-manual.md#L143-L170) | 715 | read document text, regex search, count words, get lines, select, scroll, edit or format text, trim whitespace, undo, live marks | `doc, readtext, match, counts, selection, visible, codeblocks, mark, lineat, select, edit, format, whitespace, undo, redo, utf16, ranges` |
| `mardo` | [L172–L201](plugin-manual.md#L172-L201) | 962 | query windows and editors, open or preview files, clipboard, persist plugin storage, HTTP fetch, error codes and quotas | `mardo, appinfo, editorinfo, windowinfo, createwindow, openuntitled, openfile, previewfile, preview, revealinfilemanager, clipboard, storage, fetch, errors, quotas` |
| `projects` | [L203–L222](plugin-manual.md#L203-L222) | 589 | list folder, read vault files, write create rename move trash files, obsidian vault, vault-scale incremental indexing cache | `project, files, list, read, write, createdirectory, move, trash, root, git, obsidian, vault, index, cache, storage, incremental` |
| `exec` | [L224–L235](plugin-manual.md#L224-L235) | 237 | run git, shell commands, pandoc, linters, spawn LSP server, stream stdio | `exec, process, git, cli, shell, run, stream, stdout, stderr, lsp, kill, permissions` |
| `ui` | [L237–L265](plugin-manual.md#L237-L265) | 870 | status bar text, left/right sidebars, modals, pickers, context menus, inline highlights, theme colors, source code mode | `ui, onrender, items, text, style, sidebar, explorer, panel, picker, menu, modal, left, right, top, bottom, theme, css, --mardo-, source-code, hover, click` |
| `layout` | [L267–L279](plugin-manual.md#L267-L279) | 265 | tabs, split view, side-by-side panes, host multiple editors, window close behavior | `layout, tabs, split, panes, multi-editor, window, focus, close, axis, row, column` |
| `typography` | [L281–L289](plugin-manual.md#L281-L289) | 521 | custom fonts, screenplay margins, text alignment, line-height, uppercase, letter-spacing | `typography, font, font-family, font-size, font-weight, text-align, justify, margin, indent, line-height, max-width, text-transform, uppercase, unicode, screenplay` |
| `html` | [L291–L304](plugin-manual.md#L291-L304) | 1036 | build 120 fps webview sidebar, game render loop, virtual scroll pool, live previewFile, kanban board, whiteboard, inline widget, pass data, handle links focus and undo | `html, webkit, webview, mardo-item, mardo.send, mardodata, data, plugin-url, links, focus, resize, undo, 120fps, game-loop, performance, previewfile, virtual-scroll, sidebar` |
| `keyboard` | [L306–L318](plugin-manual.md#L306-L318) | 464 | take keys, vim mode, autocomplete popup, ghost text, manifest shortcuts, cmd-period escape | `keyboard, keys, take, keydown, ghost, complete, trigger, shortcuts, commands, vim, cmd-period, regex, ping-pong` |
| `limits` | [L320–L326](plugin-manual.md#L320-L326) | 368 | local ES module imports, worker timeouts, memory limits, IPC caps, testing plugins | `modules, esm, import, export, worker, killable, watchdog, timeout, memory, ipc, caps, limits, testing` |

## Retrieval

- **MCP:** `read_plugin_manual(sections: ["quickstart", "ui"])` or `read_plugin_manual(query: "sidebar webkit undo")` or `read_plugin_manual(sections: ["all"])`.
- **CLI:** `mardo plugin manual --index`, `mardo plugin manual --section ui,html`, `mardo plugin manual --search "git exec"`, or `mardo plugin manual` (full).
- **Local files:** read only the exact line range from `plugin-manual.md` listed above.

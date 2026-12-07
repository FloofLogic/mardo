# Mardo plugins

Mardo Plugin API v1 (`"api": 1`). A plugin is a folder containing `plugin.json`
and JavaScript—no SDK, subclass, package manager, or build step. Native macOS
hosting is implemented; Linux hosting is not. Runtime architecture lives in
[`design/plugins.md`](design/plugins.md); open defects live in
[`../BUGS.md`](../BUGS.md). AI/task lookup index:
[`plugin-manual-index.md`](plugin-manual-index.md).

- **Trust policy:** Mardo core and first-party Floof Logic plugins are safe.
  Third-party and AI-authored plugins run with full user trust **at your own
  risk**—Mardo does not sandbox them. `permissions` declares API use, not a
  security boundary.
- **Explicit inputs:** Required fields, targets, item kinds, and bounds must be
  supplied. Invalid inputs throw with `error.code`; Mardo never guesses targets
  or silently clamps ranges.

## Start with two files
<!-- ai: id=quickstart | tasks="build first plugin, starter boilerplate, install and test locally" | tags="quickstart, starter, hello-world, setup, install, hot-reload, cli, mcp, manual" -->

Create `you.words/plugin.json`:

```json
{
  "api": 1,
  "id": "you.words",
  "name": "Words",
  "version": "0.9.0",
  "main": "main.js",
  "scope": "editor",
  "documents": ["*.md", "*.markdown"],
  "permissions": []
}
```

Create `you.words/main.js`:

```js
export function onLoad({mardo, doc}) {
  let words = doc.counts({range: "all"}).words;
  return {
    on: {
      pause() { words = doc.counts({range: "all"}).words; },
    },
    onRender() {
      const info = mardo.editorInfo({editor: doc.id});
      if (!info) return [];
      return [{
        id: "words",
        kind: "text",
        at: {window: info.window, place: "bottom-right"},
        text: `${words} words`,
        style: "color: var(--mardo-muted)",
      }];
    },
  };
}
```

Install and iterate:
- `mardo plugin install ./you.words` (or catalog ID, HTTPS `.zip`, double-click `.mardoplugin`/`.zip`, `mardo://plugin/install?id=...`, or **Settings (`Cmd-,`) → Plugins → Install…**). Reinstall to hot-reload.
- `mardo plugin list --json` inspects enabled state and live runtime diagnostics; `mardo plugin remove you.words` uninstalls.
- `mardo plugin search [query] [--json]` queries the catalog; `mardo plugin manual [--index | --section <id> | --search <query>]` reads this manual offline.

## Lifecycle
<!-- ai: id=lifecycle | tasks="onLoad, onRender, onUnload, editor vs app scope, state persistence, alarms" | tags="lifecycle, onLoad, onRender, onUnload, scope, editor, app, closures, ready, alarm" -->

`onLoad({mardo, doc, settings})` synchronously constructs one instance and returns `{on?, onRender?, onUnload?}`:
- `"scope": "editor"` — one instance per open editor `≤ 16 MiB` matching `documents`, with `doc` defined.
- `"scope": "app"` — one app-wide instance (even with 0 open editors), with `doc` undefined.
- Use `on.ready` for initial `async` work (`project.read`, `mardo.exec`, `fetch`) instead of floating promises inside `onLoad`.

Rules:
- **Closures are ephemeral:** No auto-serialized `state` bag; reload creates a fresh instance with empty closures. Persist cross-session data explicitly via `mardo.storage`. `settings` is read-only.
- **Subscription is `on`:** Omit unused events; no idle tick runs. Unknown hooks/events or non-function handlers fail init with `invalid`.
- **Retained UI (`onRender`):** Runs synchronously after each subscribed update turn (< 1 ms; display frames never call plugin code). Must return either a **strict array of valid item objects** (`[]` clears; any falsy element like `false`/`null`/`undefined` throws `invalid`) or explicit `false` to keep the prior scene unchanged. Returning `undefined` or omitting/nulling a required field throws `invalid` and preserves the prior scene.
- **`onUnload()`:** Optional, synchronous, final on close/disable/reload (not a close veto or crash guarantee). Use `kind: "alarm"` for session timers instead of long process timers.

## Manifest (`plugin.json`)
<!-- ai: id=manifest | tasks="write plugin.json, declare commands, add plugin settings, store API key secret in keychain, configure permissions" | tags="manifest, plugin.json, permissions, settings, secret, keychain, api-key, commands, shortcut, documents, minMardo" -->

Required fields:
- `"api": 1`, `"id"`, `"name"`, `"version"` (optional `"minMardo": "X.Y.Z"` for additive v1.x features), `"main"`
- `"scope"`: `"editor"` or `"app"` (no default)
- `"permissions"`: explicit string array (`[]` if none)
- `"documents"`: required non-empty glob array in `"editor"` scope (e.g. `["*.md", "*.markdown"]`, `["*.fountain"]`, `["*"]`); forbidden in `"app"` scope

Optional fields:
- `"folders": true` (`"app"` scope + `"files"` permission only): opts the plugin into `mardo <directory>` and folder drops, admitting the opened directory as an active project root and firing `on.openFolder({root, window})`.
- `"commands"`: `[{id, title, key?}]` → fires `on.command({command, window, editor})`.
- `"settings"`: `[{id, title, type, default?, choices?}]` → read-only `settings[id]`. Types: `text`, `number`, `boolean`, `choice` (needs `choices`), `secret` (stored in OS keyring). `"default"` is required for every non-`secret` setting.

Permissions:
- `edit`: `doc.edit`, `doc.undo`, `doc.redo`.
- `files`: `project.list`, `project.read`, `mardo.openFile`, `mardo.previewFile`, `mardo.revealInFileManager`, relative URLs / file links in HTML.
- `files:write`: `project.write`, `project.createDirectory`, `project.move`, `project.trash` inside active project roots.
- `network:<host>`, `network:*`, or `network:ask` (asks once per site for document-supplied code such as JSX).
- `exec:<program>` (exact bare name on `PATH`, e.g. `exec:git`, or exact absolute path) or `exec:*`. Bare `exec` is invalid.
- `clipboard`: `mardo.clipboard` plain-text read/write.
- No permission needed for document reads, `doc.select`, `mardo.*Info`, or private `mardo.storage`.

## Events (`on`)
<!-- ai: id=events | tasks="handle typing, pause, on.save, beforeSave, paste, drop, file watcher, clicks, pickers, async races" | tags="events, on, ready, change, pause, beforeSave, on.save, paste, drop, watcher, command, click, message, pick, query, menu, dismiss, alarm, execOutput, execExit, async" -->

Every handler receives one named payload object. Interaction events are split by source:

| Key | Cause | Payload |
| --- | --- | --- |
| `ready` | Once right after `onLoad` (both scopes; supports `async` init) | `{editor, window}` (`null` in `"app"`) |
| `change` | Keystroke, cursor/selection move, or scroll (stay < 16 ms) | `{editor, window, edits}` |
| `pause` | 300 ms after typing stops; other plugins' edits arrive here | `{editor, window, edits}` |
| `beforeSave` | Opt-in, **strictly synchronous**, time-capped pre-save hook | `{editor, window}` |
| `save` | Post-save notification (file already on disk; never blocks Save) | `{editor, window}` |
| `key` | Taken key (ordered; later keys queue until turn finishes) | `{editor, window, key}` |
| `paste` | Non-blocking post-paste into editable doc (suppressed in View) | `{editor, window, range, text, html, files}` |
| `drop` | Files dropped onto editable doc (suppressed in View) | `{editor, window, range, files}` |
| `editorLoaded` | Native editor instance ready (`"app"` scope) | `{editor, window}` |
| `editorChanged` | Editor metadata changed (path, dirty, focus, window, mode) | `{editor, window}` |
| `editorClosed` | Native editor instance closed | `{editor, window}` |
| `windowClosed` | Native window closed (`"app"` scope; drop per-window caches) | `{window}` |
| `focusRequested` | Focus targeting hidden editor; reveal & publish layout else fallback | `{editor, window}` |
| `openFolder` | Folder opened via `mardo <dir>` or Dock drop (`"folders": true`) | `{root, window}` |
| `files` | Active project files created/changed/moved/deleted (own writes incl.) | `{root, paths}` |
| `command` | Declared manifest command | `{command, window, editor}` |
| `click` | Native `click` on `"text"`/`"style"`, or HTML `data-*` click | `{id, window, editor, data}` |
| `message` | WebKit `mardo.send({id, data})` | `{id, window, editor, data}` |
| `pick` | `"picker"` choice, prompt submit, or cancel/dismiss | `{id, window, editor, data, query, cancelled}` |
| `query` | Debounced input from `"picker"` (`mode: "query"`) | `{id, window, editor, query}` |
| `menu` | Editor context `"menu"` choice | `{id, window, editor, data}` |
| `complete` | Editor `"complete"` choice (after Mardo inserts `choice.insert`) | `{id, window, editor, data}` |
| `dismiss` | User dismissed a `"modal"` (Escape or backdrop click) | `{id, window, editor}` |
| `alarm` | Session alarm timestamp reached | `{id}` |
| `execOutput` | Chunk from `mardo.exec({mode: "stream"})` | `{id, stream: "stdout" \| "stderr", text}` |
| `execExit` | `mardo.exec({mode: "stream"})` child process exited | `{id, code, signal}` |
| `settings` | User changed settings in Settings → Plugins | `{}` |

Details:
- **App-scope doc events:** Subscribing to `change`/`pause`/`beforeSave`/`save`/`paste`/`drop` in `"app"` scope receives events for all open non-capped (`≤ 16 MiB`) editors with zero overhead when unsubscribed.
- **`edits` / `paste` / `drop`:** `edits` are live ranges since your last delivery (deletions are empty ranges). `paste`/`drop` provide live `range` (`[from, to]` pasted span, `[caret, caret]`, or drop point), `text`/`html` (`string | null`, `null` if absent or > 4 MiB), and `files: [{path, name, mime, size}]`.
- **`files` watcher (macOS):** Coalesced relative-path hints (`dir/` for directories; `"./"` means rescan root), including external changes to closed files. Caps at 10,000 paths / 1 MiB metadata (overflow emits `"./"` + `cap_exceeded`). Active only while subscribed; excludes private plugin/storage dirs; never alters Follow Live Edits.
- **Async rules:** Any handler except `beforeSave` may `await` (64 pending-op cap → `cap_exceeded`). Resuming after `await` starts a **new Undo step**; stopped/reloaded instances drop late replies. For safe async edits, capture `doc.version` and a plain `[...range]` before `await`, skip if `doc.version` changed, or use live `doc.mark` and re-check text. Use a closure counter to discard out-of-order UI replies.

## Documents (`doc`)
<!-- ai: id=doc | tasks="read document text, regex search, count words, get lines, select, scroll, edit or format text, trim whitespace, undo, live marks" | tags="doc, readText, match, counts, selection, visible, codeBlocks, mark, lineAt, select, edit, format, whitespace, undo, redo, utf16, ranges" -->

Synchronous, in-memory over Mardo's piece table. Offsets are **UTF-16 integers**; `[from, to]` excludes `to`. **Zero silent clamping:** negative, fractional, boolean, `NaN`, `Infinity`, inverted, or `> doc.length` throws `invalid`. Files `> 16 MiB` are `capped: true` and skip editor plugins.

| Call | Result |
| --- | --- |
| `doc.id` | Opaque native editor ID string |
| `doc.length` | Current UTF-16 character length (integer) |
| `doc.version` | Monotonic revision integer (increments per text edit; O(1) async staleness check) |
| `doc.readText({range: [from, to]})` | Substring in `0..doc.length` |
| `doc.readText({all: true})` | Full text (avoid on keystrokes) |
| `doc.match({pattern: /re/, range: [from, to] \| "all"})` | Paragraph-scoped `[{at, text, line, captures}]` (0-based `line`) |
| `doc.counts({range: [from, to] \| "all"})` | `{words, characters, lines}` |
| `doc.selection()` / `doc.visible()` | Live `[from, to]` |
| `doc.codeBlocks()` | Front matter & fenced code `[{at, lang}]` (`"frontmatter"` or fence word) |
| `doc.mark({range: [from, to]})` | Live `[from, to]` |
| `doc.lineAt({line})` / `doc.lineAt({offset})` | O(log N) `{line, range}` or `{line, character, range}` (0-based, excludes newline, 0 text copied) |
| `doc.select({range: [from, to], align: "nearest" \| "top" \| "center" \| "bottom"})` | Selects & scrolls (no permission) → `true` |
| `doc.edit({range: [from, to], text})` | Replaces range (`edit`) → `true`, or `false` in View mode |
| `doc.edit({edits: [{range, text}, ...]})` | Atomic non-overlapping batch (`edit`; overlap throws `invalid`) → `true` or `false` in View mode |
| `doc.undo()` / `doc.redo()` | Native undo/redo (`edit`) → boolean (`false` in View or empty stack) |
| `await doc.focus()` / `await doc.close()` | Same as `mardo.editor({editor: doc.id})` |

Rules:
- **Live ranges:** Returned ranges (`selection`, `visible`, `edits`, `match`, `codeBlocks`, `mark`, `lineAt`) follow edits (insertions at `from` shift right; insertions at `to` stay outside; full deletion collapses to `[pos, pos]`). `[...r]` snapshots plain numbers. Native calls rebase tracked ranges across concurrent input; stale plain ranges or mid-query revision changes fail with `invalid`.
- **Regex:** Matches per paragraph (never across blank lines; `^`/`$` are paragraph boundaries, or lines with `m`). Avoid leading lookbehind and `/u` with emoji on macOS JSC.
- **Undo grouping:** Synchronous edits in one turn (and `change` edits joining their causal typing input) undo/redo as one action. Intervening human input, Save, Undo/Redo, and async resumptions start a new group. Cap: **512 edit records / 32 MiB** per group (`cap_exceeded` before mutation); history evicts whole groups. `change` events in one input cycle coalesce; settling a plugin's own edit never feeds back as human `change`.

## App, windows, editors, clipboard, storage, and fetch (`mardo`)
<!-- ai: id=mardo | tasks="query windows and editors, open or preview files, clipboard, persist plugin storage, HTTP fetch, error codes and quotas" | tags="mardo, appInfo, editorInfo, windowInfo, createWindow, openUntitled, openFile, previewFile, preview, revealInFileManager, clipboard, storage, fetch, errors, quotas" -->

Snapshots/handles are synchronous; OS/window/network/storage calls are `async`. Missing/closed lookups return `null` (always check before building targets). Re-query metadata after moves.

| Call | Result |
| --- | --- |
| `mardo.appInfo()` | `{apiVersion: 1, appVersion, platform: "macos" \| "linux", windows: string[], editors: string[], projects: string[]}` |
| `mardo.editorInfo({editor})` | `{id, path, root, dirty, focused, window, mode, capped}` or `null` |
| `mardo.windowInfo({window})` | `{id, focused, editors: string[], root}` or `null` |
| `mardo.editor({editor})` / `mardo.window({window})` | Handle (`doc.*`/`focus`/`close` or `id`/`focus`/`close`) or `null` |
| `mardo.project({root})` | Project handle for an active root, or `null` |
| `await mardo.createWindow()` | New window ID, or `false` |
| `await mardo.openUntitled({window: winId \| "new"})` | Ready editor ID, or `false` |
| `await mardo.openFile({root, path, window: winId \| "new", focus?, line?})` | Ready editor ID, or `false` (`files`; text only; `focus: false` keeps sidebar keyboard focus when opening inside `winId`; optional 1-based positive integer `line` scrolls and places the caret on that line) |
| `await mardo.previewFile({root, path, window: winId, line?})` | `true` or `false` (`files`; zero-detach read-only preview inside `winId` for Markdown/text files with optional 1-based `line` jump AND native images `.png`/`.jpg`/`.jpeg`/`.gif`/`.webp`/`.bmp`/`.tiff`/`.heic`/`.avif`/`.svg` up to 32 MiB without WebKit, without creating a document, or stealing sidebar focus; clicking a text preview promotes to an editable document) |
| `await mardo.revealInFileManager({root, path})` | Reveals file/folder in Finder (`files`) → boolean |
| `await mardo.clipboard({mode: "read"})` | Plain text (`clipboard`, 4 MiB cap) → string or `false` |
| `await mardo.clipboard({mode: "write", text})` | Writes UTF-8 plain text (`clipboard`, 4 MiB cap) → boolean |
| `await mardo.storage({mode: "read", key})` | Persisted JSON value (no permission) → value or `null` |
| `await mardo.storage({mode: "write", key, value})` | Atomic strict-JSON write (1 MiB / 256 keys; non-JSON throws `not_json`) → `true` |
| `await mardo.storage({mode: "delete", key})` | Deletes key → boolean (`false` if absent) |
| `await mardo.storage({mode: "list"})` | Sorted stored keys → `string[]` |
| `await handle.focus()` | Focuses editor/window (reveals hidden editor via `focusRequested` with native fallback) → boolean |
| `await handle.close()` | Native Save/Discard/Cancel close → boolean (`false` on cancel or failed Save) |

Details:
- **Private storage:** Atomic JSON file per plugin ID (`Application Support/Mardo/PluginData/<id>` on macOS, `$XDG_DATA_HOME/mardo/plugin-data/<id>` on Linux; deleted on uninstall). Keys match `/^[A-Za-z0-9._:-]{1,128}$/` (not `.`/`..`). Values must be pure JSON (`Set`/`Map`/`Date`/`RegExp`/`Function`/`NaN`/`Infinity`/`undefined`/cycles throw `not_json`).
- **Network (`fetch`):** `await fetch(url, {method?, headers?, body?})` (`network:<host>` / `network:*` / `network:ask`; HTTP(S), `GET` default, string body) returns `{ok, status, text(), json()}` (async body readers; text/JSON subset only, no `AbortController`/streaming). HTTP errors return `ok: false`; transport errors reject with `network_error`. Caps: **8 MiB** response, **30 s** timeout.
- **Errors & event quotas:** Ordinary refusals/cancellations return `false`; missing lookups return `null`. Contract/cap errors throw with `error.code`: `permission_denied`, `invalid`, `not_json`, `cap_exceeded`. Per-event quotas (survive `await`/microtasks, 256 retained budgets): **10 opens** (`createWindow`/`openUntitled`/`openFile`), **1,000 file mutations**, **64 pending ops**, **10,000 matches/entries**.

## Projects and files (`project`)
<!-- ai: id=projects | tasks="list folder, read vault files, write create rename move trash files, obsidian vault, vault-scale incremental indexing cache" | tags="project, files, list, read, write, createDirectory, move, trash, root, git, obsidian, vault, index, cache, storage, incremental" -->

`info.root` is the window's explicitly opened folder (if the document lies under it), else the nearest ancestor containing `.git` or `.obsidian` (up to 8 levels), else the document's folder. `const project = mardo.project({root})` takes relative paths (`""` = root; absolute paths throw `invalid`; `.git` is write-protected):

| Call | Result |
| --- | --- |
| `await project.list({dir})` | `[{name, dir, size, modified, created}]` or `null` (`files`; `> 10,000` throws `cap_exceeded`) |
| `await project.read({path, range: "all" \| {offset, length}})` | Text or `null` (`files`; 1 MiB cap; binary returns `null`; byte `offset`/`length` splitting a UTF-8 scalar returns `null`) |
| `await project.write({path, text, mode: "create" \| "overwrite"})` | Boolean (`files:write`; trailing `/` throws `invalid`; `"create"` refuses existing; `"overwrite"` is atomic on closed/clean files, `false` if open with unsaved edits) |
| `await project.createDirectory({dir})` | Boolean (`files:write`; non-overwriting mkdir) |
| `await project.move({from, to})` | Boolean (`files:write`; non-overwriting; open docs follow) |
| `await project.trash({path})` | Boolean (`files:write`; OS Trash; open docs close) |

**Editing project files safely:** Check `mardo.appInfo()` / `mardo.editorInfo({editor})` first—edit already-open files via `mardo.editor({editor}).edit(...)`, and write closed files via `project.write({..., mode: "overwrite"})`.

**Vault-scale incremental indexing (zero host bloat):** Never re-read the entire vault on `ready`, `pause`, or `files`. `project.list({dir})` returns `{modified, size}` for every entry:
1. Persist a compact `{m: modified, s: size, ...extracted}` index per root in `mardo.storage` (bounded well below the 1 MiB / 256-key cap—store extracted links/tags/items, never full file bodies). On startup, skip `project.read` whenever `entry.modified === cached.m && entry.size === cached.s`.
2. Update incrementally: on `on.pause({editor})`, re-parse only that editor's live buffer; on `on.files({root, paths})`, re-read only the touched relative `paths` (full walk only when a path ends in `/` or the root has not been indexed yet).
3. For ad-hoc full-text search across huge repos, shell out to `rg` or `git grep` via `mardo.exec` (`exec:rg` / `exec:git`) rather than loading every file into JS.

## Processes (`mardo.exec`)
<!-- ai: id=exec | tasks="run git, shell commands, pandoc, linters, spawn LSP server, stream stdio" | tags="exec, process, git, cli, shell, run, stream, stdout, stderr, lsp, kill, permissions" -->

| Call | Result |
| --- | --- |
| `await mardo.exec({mode: "run", program, args, cwd, timeoutMs, stdin?, env?})` | `{code, signal, stdout, stderr, timedOut}` or `false` on spawn failure (`args: string[]`, absolute `cwd`, `timeoutMs: 1..300000`) |
| `await mardo.exec({mode: "stream", id, program, args, cwd, env?})` | `{id, write({text}), closeStdin(), kill()}` or `false` on spawn failure (unique live `id`; emits `execOutput`/`execExit`) |

Rules:
- Needs `exec:<program>` (exact bare `PATH` name or exact absolute path) or `exec:*`. Relative `program` paths throw `invalid`.
- Non-zero exits resolve normally; spawn failures return `false`.
- Caps: **8 live child processes** per instance (`cap_exceeded`), **4 MiB** buffered output per stream. Blocked `write()` returns `false` after ≤ 1 s. On `onUnload`/reload/disable, Mardo kills (`SIGTERM` → `SIGKILL`) and reaps the owned process group with no late events.

## UI descriptions (`onRender`)
<!-- ai: id=ui | tasks="status bar text, left/right sidebars, modals, pickers, context menus, inline highlights, theme colors, source code mode" | tags="ui, onRender, items, text, style, sidebar, explorer, panel, picker, menu, modal, left, right, top, bottom, theme, css, --mardo-, source-code, hover, click" -->

Return a strict array of `{id, kind, at, ...}` items (`[]` clears; unique IDs; omitted items disappear) or `false` (retain prior scene). Optional `style`/`placeholder`/choice `detail` must be strings. Filter/query pickers and menus require `choices` (`[]` when empty); prompt pickers may omit it.

| `kind` | `at` | Required | Optional |
| --- | --- | --- | --- |
| `"text"` (0 WebKit) | `{editor, range \| margin}` or `{window, place}` | `text` | `style`, `click`, `hover` |
| `"style"` (0 WebKit) | `{editor, range \| match \| place: "editor"}` or `{window, place: "window"}` | `style` and/or `hover` (`style` only on `"window"`) | `click` (editor only) |
| `"html"` (WebKit) | `{editor, range \| margin \| place: "view"}` or `{window, place}` | `html` | `data`, `style` (`range` only), `hover` |
| `"ghost"` (0 WebKit) | `{editor, position}` | `text` | — |
| `"keys"` (0 WebKit) | `{editor}` | `take: "all" \| string[]` | — |
| `"picker"` (0 WebKit) | `{window}` | `mode: "filter" \| "query" \| "prompt"`, `choices` (`filter`/`query`) or `placeholder` (`prompt`) | `placeholder` (`filter`/`query`) |
| `"menu"` (0 WebKit) | `{editor}` | `choices: [{title, detail?, data}]` | — |
| `"complete"` (0 WebKit) | `{editor, trigger: /re/}` | `choices: [{title, insert, detail?, data?}]` | — |
| `"layout"` | `{window}` | `layout: {axis: "row" \| "column", children: [...]}` | — |
| `"alarm"` | `{scope: "session"}` | `time` (epoch ms) | — |

Window `place` values:
- `"left"` / `"right"`: native resizable (`160..480` pt), tabbed sidebars around the center area.
- `"top"` / `"bottom"` / `"top-left"` / `"top-right"` / `"bottom-left"` / `"bottom-right"`: edge bars and corners (`"bottom"` with `"html"` sizes as a 180 pt drawer).
- `"modal"`: floating dialog (`"html"` or `"text"`). At most 1 modal and 1 picker per window (highest Settings order wins). Escape/backdrop dismisses unconditionally and fires `on.dismiss`; a dismissed `id` stays hidden until removed or replaced with a new `id`.
- `"window"` (`"style"` only): overrides any of the 13 `--mardo-*` tokens and optional `color-scheme: light | dark` for window chrome, canvas, and WebKit views; cascades per token in Settings order and reverts on unload.

Native styling & modes:
- **Prefer zero-WebKit `text`/`style`.** Native `style` accepts `color`, `background`/`background-color`, `font-weight/style/family/size`, `text-decoration*`, `text-underline-offset`, `text-transform`, `opacity`, `letter-spacing`, `border-radius`, `display: none`; whole-line/editor also accept `text-align`, `margin-left/top/bottom`, `max-width`, `text-indent`, `line-height`, `border-left`; editor also accepts `caret-shape: bar|block|underline`, `caret-scroll: center|normal`, and `--mardo-*`. Hidden text reveals under the caret.
- **`hover`:** explicit `{text: "..."}` or `{html: "..."}`. **`click`:** JSON payload sent to `on.click`.
- **Modes:** View & Rendered Edit apply all visuals. **Source Code** suppresses `display: none`, `text-transform`, inline `html`, and `place: "view"`, keeping non-hiding styles, margins, sidebars, edges, and keys. HTML/PDF export and Quick Look run no plugins in v1.
- **13 theme CSS variables** (update with 0 plugin calls): `--mardo-text`, `--mardo-muted`, `--mardo-background`, `--mardo-panel`, `--mardo-accent`, `--mardo-info`, `--mardo-success`, `--mardo-warning`, `--mardo-error`, `--mardo-highlight`, `--mardo-border`, `--mardo-font`, `--mardo-mono`.

## Multi-editor layouts (`kind: "layout"`)
<!-- ai: id=layout | tasks="tabs, split view, side-by-side panes, host multiple editors, window close behavior" | tags="layout, tabs, split, panes, multi-editor, window, focus, close, axis, row, column" -->

Layout children explicitly declare `id` and `kind`:
- `{id, kind: "editor", editor: editorId, grow?}`
- `{id, kind: "text", text, style?, click?, width? | height?, grow?}`
- `{id, kind: "html", html, data?, width? | height?, grow?}`
- `{id, kind: "layout", layout: {axis, children}, width? | height?, grow?}`

Rules:
- Highest Settings-order layout plugin owns a window's center area; sidebars sit around it so Tabs + File Explorer + sidebars coexist.
- New editors opened with `window: winId` join that native window (controller, canvas, toolbar; `editorLoaded.window` matches). Hidden editors stay members; focusing restores them; closing the active editor promotes a peer. Invalid targets return `false` before creating a document; reopening an open file reuses its existing editor and window.
- Window close reviews every hosted document before closing any (cancel or new unreviewed edits preserve the whole composition). Cross-window layouts whose native ownership would close unrelated editors return `false`.

## Native typography and styling
<!-- ai: id=typography | tasks="custom fonts, screenplay margins, text alignment, line-height, uppercase, letter-spacing" | tags="typography, font, font-family, font-size, font-weight, text-align, justify, margin, indent, line-height, max-width, text-transform, uppercase, unicode, screenplay" -->

Native typography participates in measurement, wrapping, drawing, selection, and hit testing:
- **Fonts:** Installed faces and fallback lists; `serif`, `sans-serif`, `monospace`, system aliases, `var(--mardo-font)`/`var(--mardo-mono)` work with 0 WebKit. Weights: `normal`, `bold`, `bolder`, `lighter`, `1..1000`. Styles: `normal`, `italic`, `oblique`.
- **Units:** `px`, `pt` (4/3 `px`), `em`, `rem` (resolved body size), `ch` (native zero-glyph advance), `%`. Keywords `xx-small`..`xx-large`, `smaller`, `larger`, `letter-spacing: normal`, `line-height: normal`, positive unitless line-height multipliers, `max-width: none`. Font/line-height/tracking `%` uses font size; margin/indent/width `%` uses column. Vertical margins must be `≥ 0`; sizes/line-heights `> 0`; horizontal margins/indent/tracking may be negative. Unsupported expressions (e.g. `calc(...)`) throw `invalid`.
- **Line geometry:** Applies at each physical source line or table cell's first visible byte and follows soft wraps. `text-align`: `left|right|center|start|end|justify`. `indent` affects first soft row; vertical margins reserve layout space. Font-relative and `px` lengths follow text zoom except fixed editor `max-width` (120 pt min, available-window cap, zoom-independent). Margin `text` labels clip inside the right margin. Removing styles restores theme layout & table measurements.
- **`text-transform`:** `none|uppercase|lowercase|capitalize` is presentation-only; Unicode expansions (`ß` → `SS`) preserve exact two-edge source affinity, canonical bytes, and Undo; rich attachments (images/math) are never rewritten; Source Code shows literal text.
- **Bounds:** Per editor: **10,000** combined spans, **256** distinct styles, **16** font fallbacks / **4,096** family-name bytes, font size `≤ 4,096 pt`, line-height/tracking `≤ 32,000 pt`, raw lengths `≤ 1,000,000` (`cap_exceeded`), absolute editor `max-width ≤ 32,000 px`. Unrepresentable styles log a `native style` diagnostic and retain/restore neutral typography without touching bytes or Undo.

## HTML and WebKit views (`kind: "html"`)
<!-- ai: id=html | tasks="build 120 fps webview sidebar, game render loop, virtual scroll pool, live previewFile, kanban board, whiteboard, inline widget, pass data, handle links focus and undo" | tags="html, webkit, webview, mardo-item, mardo.send, mardodata, data, plugin-url, links, focus, resize, undo, 120fps, game-loop, performance, previewFile, virtual-scroll, sidebar" -->

- **Mount:** HTML/CSS/SVG/canvas/script renders inside `<mardo-item item="id">` (lazy `WKWebView`; 0 WebKit cost unless used).
- **Assets, links & focus:** Relative URLs resolve from the document's folder; `plugin:file.js` / `plugin:file.css` loads local plugin files. Relative `<a href>` file links open in Mardo (`files` permission); Mardo's shell honors `ev.defaultPrevented`, so custom click handlers must call `ev.preventDefault()` (and `ev.stopPropagation()`) to avoid double-opening. For interactive or virtualized lists, prefer `<div class="row">` over `<a href>` to avoid link-matching and focus quirks. Listen for `keydown` on `document` (guarding inputs/buttons) and call `root.focus({preventScroll: true})` on `mousedown` so keyboard navigation works immediately on any click inside the view.
- **Messaging & live data:** `data-*` element clicks send `on.click({id, window, editor, data})`. Scripts send JSON via `mardo.send({id, data})` → `on.message({id, window, editor, data})`. Item `data` is copied onto `<mardo-item>.data` and emits `mardodata` without reloading HTML; because `<script type="module">` runs asynchronously, read `item.data` on mount **and** listen for `mardodata`.
- **120 Hz read-only game render loop (required for scrollable/interactive views):** Decouple input from DOM writes so scrolling and navigation stay inside an 8.33 ms (120 fps) budget with zero hot-path allocations:
  - Event handlers (`scroll`, `keydown`, `click`, `drag*`, `mardodata`, `resize`) mutate only plain state `S` and set dirty bits (`dirty |= FLAG`), scheduling one `requestAnimationFrame(renderFrame)` (0% idle CPU when clean). Never call `replaceChildren()` or rewrite header `innerHTML` on scroll.
  - Inside `renderFrame()`, perform one layout-read phase (`scrollTop`, `clientHeight`) followed by one pure read-only write pass over `S`.
  - Pre-allocate a fixed ring pool of row elements (`pool[i % P]`) sized once to viewport + buffer; position via GPU-composited `transform: translate3d(0, y, 0)` with `contain: layout style paint` and `will-change: transform` (never mutate `top` or animate transitions on scroll). Update pre-created `Text` nodes in place (`textNode.nodeValue`), share one `<svg><defs><symbol>` sprite sheet via `<use href="#..."/>`, draw repeating indent guides with CSS gradients, and reuse one floating `<input>` for inline rename so steady-state scrolling allocates and removes **0 DOM nodes**.
- **Read-only live browsing (`mardo.previewFile`):** For live browsing (arrowing or single-clicking files in a sidebar, tree, or graph), coalesce calls to `mardo.previewFile({root, path, window, line?})` on `requestAnimationFrame` instead of `mardo.openFile` or a `setTimeout` debounce. `previewFile` rebinds a single reusable read-only native canvas in place (< 1 ms, zero `contentView`/`NSToolbar` rebuild, zero sidebar detach, zero `NSDocument` churn, sidebar keeps focus; clicking a text preview promotes to an editable document) and also displays native images (`.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, `.bmp`, `.tiff`, `.heic`, `.avif`, `.svg`, ≤ 32 MiB) directly via AppKit with zero WebKit. Reserve `mardo.openFile({..., focus: true, line?})` for explicit edit intent (`Enter`, double-click), and do not rescan directories (`project.list`) on cursor/preview moves.
- **WebView error diagnostics:** Uncaught `window.onerror` and `unhandledrejection` errors inside a plugin's `WKWebView` are forwarded automatically to that plugin's live diagnostics (`where: "webview"`) in `mardo plugin list --json`, MCP `list_plugins`, and **Settings → Plugins** (with a one-click **Copy Error for AI** button when errors exist).
- **File display clarity:** In file trees and pickers, show real file extensions (`README.md`, `image.png`, `build.log`) rather than stripping extensions into tag pills, and make Markdown files visually unmistakable.
- **Sizing & Undo:** Inline range items auto-size via `ResizeObserver` (avoid `height: 100vh` inline). Focused plugin WebViews receive AppKit `Edit → Undo` / `Redo` as standard `Cmd+Z` / `Cmd+Shift+Z` `keydown` events.

## Keyboard, completion, and shortcuts
<!-- ai: id=keyboard | tasks="take keys, vim mode, autocomplete popup, ghost text, manifest shortcuts, cmd-period escape" | tags="keyboard, keys, take, keydown, ghost, complete, trigger, shortcuts, commands, vim, cmd-period, regex, ping-pong" -->

Prefer native handling before taking raw keys:
- **`ghost`:** `{id, kind: "ghost", at: {editor: doc.id, position}, text}` — `Tab` inserts; any other key/edit dismisses. Fetch in `pause`.
- **`complete`:** `{id, kind: "complete", at: {editor: doc.id, trigger: /re/}, choices: [{title, insert, detail?, data?}]}` — capture 1 ends at cursor. Mardo filters case-insensitively natively, handles arrows/Enter/Tab/Escape, replaces capture with `insert`, then fires `on.complete`. First matching list wins.
- **`keys`:** `{id, kind: "keys", at: {editor: doc.id}, take: ["enter", "tab"] | "all"}` — suppresses native input and fires `on.key` in order (queue cap: 256; stay < 8 ms).

Key syntax & precedence:
- Characters or `escape`, `enter`, `tab`, `backspace`, `delete`, `space`, `left/right/up/down`, `home/end`, `pageup/pagedown`, prefixed in `ctrl-alt-shift-` order.
- Put `Cmd` shortcuts in manifest `commands[].key`. Mardo's built-in shortcuts always win over plugins; Settings order breaks plugin ties. Mardo retains `cmd-q/w/tab/,/.`, `cmd-shift-p` (Page Setup), `cmd-shift-k` (Command Palette), and IME. Every declared manifest command is automatically discoverable and runnable from Mardo's native zero-WebKit **Command Palette** (`View → Command Palette…`, `⇧⌘K`).
- **`Cmd-.`** unconditionally releases/reclaims taken keys. Three consecutive key handlers `> 50 ms` auto-release keys with a banner.
- **Regex & cascades:** `complete` triggers, `style` `at.match`, and `doc.match` run inside the killable JS worker (never native input/paint); edits/selection/viewport changes invalidate stale replies. Another plugin's edits arrive only in `pause`; plugin-to-plugin `pause` cascades cap at **4 rounds** (`pause_cascade_capped`). All errors/kills attribute by plugin ID in **Settings → Plugins**.

## Modules and runtime limits
<!-- ai: id=limits | tasks="local ES module imports, worker timeouts, memory limits, IPC caps, testing plugins" | tags="modules, esm, import, export, worker, killable, watchdog, timeout, memory, ipc, caps, limits, testing" -->

- **Local ESM:** Relative static `import`/`export` supports multiline declarations, named/default/namespace bindings, re-exports, and destructuring while preserving string/regex/template literals. Paths stay inside the plugin folder; bare packages, remote URLs, and dynamic `import()` are unsupported. Caps: **8 MiB** total source+generated, **1,024** modules, **128** dependency depth, **1,048,576** tokens/module, **256** nesting depth (`cap_exceeded`).
- **Killable worker:** One out-of-process POSIX JavaScriptCore child per plugin ID (shared by its instances). Turn watchdogs: **50 ms** normal, **200 ms** for `onLoad`/taken keys/`beforeSave` (native RPC wait excluded without resetting budget). Timed-out workers are killed and reaped, scenes cleared, and native editing/layout remains usable.
- **Resource bounds:** **256 MiB** physical-footprint threshold (sampled every 20 ms), **64 MiB** IPC frame, **256** queued turns, **512** unacknowledged coordinate shifts, **10,000** scene items / atomic edits, **8 MiB** `fetch` receive, **4 MiB** `exec` stream buffer. Isolation is resource containment, not a security sandbox.
- **Verify:** Install with `mardo plugin install ./folder`, inspect `mardo plugin list --json` or **Settings → Plugins**, browse plugins at `mardo.app/plugins/` (source at `github.com/mardo-plugins`), and run `make plugin-check`, `make plugin-api-check`, and `make plugin-hardening-check` in the Mardo repo.

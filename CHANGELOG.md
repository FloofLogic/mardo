# Mardo release notes

## 1.2.9 — 2026-12-17

Added theme-faithful PDF export with clickable external and internal links, custom-theme HTML export, native academic LaTeX (`.tex`) export, and streaming semantic NDJSON export with staged assets across File → Export, the Command Palette, the `mardo` CLI, and MCP.

Added a zero-WebKit declarative vector drawing API (`kind: "draw"`) with live `editorInfo.metrics` geometry and native canvas hover tooltips, and fixed plugin border-left overrides and collapsed callout layout so plugins such as Git Heat and Obsidian Callouts render natively without WebKit overhead.

Updated Rendered Edit so pressing Return starts a new paragraph and Shift+Return inserts a tight Markdown hard line break, while preserving GitHub-style soft-break rendering for existing files and literal single newlines in Source Code mode.

Hardened the in-app auto-updater so installation results are recorded before relaunch and Quick Look extensions refresh reliably across build-only updates.

Release: [v1.2.9 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.9).

## 1.2.8 — 2026-12-15

Improved macOS installation and first-launch Markdown setup with a drag-to-Applications DMG, in-app Move to Applications, faster ULFO DMG compression, clean default Markdown UTI claiming, and automatic Finder/IconServices icon refresh.

Added minimal large-file plugin primitives (`exec:plugin:<relpath>` for plugin-bundled signed helpers, `doc.revealBytes({offset, length})` for O(1) byte jumps on multi-gigabyte documents, and `doc.visualOffset`), enabling out-of-the-box support for Large Super Search and SupaDreambase.

Fixed plugin selection scrolling and footnote flicker during canvas updates.

Release: [v1.2.8 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.8).

## 1.2.7 — 2026-12-10

Fixed an issue in Settings → Plugins where the hidden empty-state overlay intercepted clicks on the installed plugins table.

Toggling plugins on or off, selecting rows, reordering, and uninstalling plugins in Settings → Plugins now respond reliably while preserving the clickable browse state when no plugins are installed.

Release: [v1.2.7 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.7).

## 1.2.6 — 2026-12-10

Added native literal-document viewing and syntax color-coding for `.log`, `.ndjson`, `.jsonl`, `.json`, `.csv`, and `.txt` files.

Added portable single-pass lexers for structured logs (ISO-8601 and syslog timestamps, tags, severity levels, logfmt key-value pairs, HTTP verbs, URLs, UUIDs, IPv4 addresses, and embedded JSON lines), line-isolated JSON/NDJSON/JSONL, and column-colored RFC 4180 CSV, rendered over bounded visible viewport bands so multi-gigabyte logs open and scroll instantly without Markdown parsing overhead.

Registered `.ndjson` and explicit `public.ndjson` / `public.log` content types with Alternate rank so Finder Open With and Always Open With work cleanly while keeping Markdown as Mardo's focus and default handler.

Release: [v1.2.6 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.6).

## 1.2.5 — 2026-12-10

Expanded Markdown file-type and Quick Look coverage to 15 extensions and 9 macOS content types.

Added first-class support for `.mdwn`, `.mkdown`, `.markdn`, and `.mmd` files across Mardo, Finder Quick Look previews and thumbnails, the `mardo` CLI, MCP, and relative links between documents (alongside `.md`, `.markdown`, `.mdown`, `.mkd`, `.mkdn`, `.mdx`, `.mdc`, `.qmd`, `.rmd`, `.mdtext`, and `.mdtxt`).

Added Quick Look and app content-type registration for `io.typora.markdown`, `net.ia.markdown`, and `net.multimarkdown.text` so Finder previews and document opening continue working reliably on Macs with Typora, iA Writer, or MultiMarkdown Composer installed.

Release: [v1.2.5 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.5).

## 1.2.4 — 2026-12-09

Added built-in catalog plugin updates in Settings → Plugins and the `mardo` CLI.

Opening Settings → Plugins (or clicking Reload) checks the live plugin catalog off the main thread with zero startup or editing background traffic. Available updates appear in a compact top banner and the Status column with one-click Update and Update All actions, SHA-256 verification, preserved plugin settings and storage, live hot-reload, and an explicit confirmation prompt only when a newer release requests additional API permissions.

Added `mardo plugin update [id] [--check] [--json]` for checking and applying compatible catalog plugin updates from the command line.

Release: [v1.2.4 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.4).

## 1.2.3 — 2026-12-09

Added native EditorConfig (`.editorconfig`) support: Mardo now honors `root`, `indent_style`, `indent_size`, `insert_final_newline`, and `spelling_language` in constant time, resolved lazily on first use with zero startup or first-paint overhead.

Tab outside lists and tables respects `indent_style` and `indent_size`, first-child list nesting stays clamped to valid CommonMark columns, Save and Save As append one undoable trailing newline when `insert_final_newline` is true, and `spelling_language` feeds native spell and grammar checks over visible prose.

Added a Settings → Editing toggle ("Use project `.editorconfig` settings", on by default) so you can turn EditorConfig off globally without modifying project files.

Release: [v1.2.3 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.3).

## 1.2.2 — 2026-12-08

Updated Mardo's app icon for macOS Tahoe Liquid Glass while keeping automatic fallback artwork on earlier macOS versions.

Modal-editing plugins now render crisp, translucent single-character block and underline carets sized to the exact character under the cursor, refreshing immediately across mode switches and Command-Period.

Pasting large rich HTML no longer truncates silently: pastes up to 4,096 tags convert immediately, and larger HTML prompts to convert the full content in the background with progress and Cancel, paste plain text, or cancel.

Document saves, PDF exports, and authored local images now flush through `F_FULLFSYNC` to match crash-recovery durability, turning Follow Live Edits off during a deferred Save finishes cleanly, and plugin cold-start initialization no longer counts against a plugin's execution budget.

Release: [v1.2.2 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.2).

## 1.2.1 — 2026-12-08

Open ordinary UTF-8 text and script files (`.sh`, `.json`, `.txt`, `Makefile`, and similar) directly in Source Code mode while continuing to refuse binary files.

Copy and paste into LinkedIn, Gmail, and modern web composers now preserves exact paragraph spacing without inserting extra blank lines.

Plugin keybindings normalize Ctrl and Alt chords cleanly across layouts, Check for Updates surfaces reliably even without a document toolbar, and macOS Accessibility automation now reports exact character rectangles, posts selection/value updates, and scans word boundaries up to 40x faster.

The `mardo` command-line tool now relinks stale app symlinks atomically, activates windows reliably on macOS 14+, wakes immediately when LaunchServices accepts a file, and survives accidental backgrounding (`&`) in short-lived shells.

Release: [v1.2.1 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.1).

## 1.2.0 — 2026-12-07

Introducing the Mardo Plugin API (v1):

- Isolated worker plugins with instant hot-reload and zero overhead until used
- Native canvas styling, typography, and completions
- Live inline HTML and WebGL embeds inside Markdown
- Sidebars, folder opening, and read-only previews
- Live plugin catalog (Settings → Plugins, CLI, and MCP)
- Command Palette (`⌘⇧K`) for Mardo and plugin tools
- GitHub README/table rendering and IME fixes

Release: [v1.2.0 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.2.0).

## 1.1.5 — 2026-12-04

Keep punctuation attached to inline code, emphasis, links, and inline images when lines wrap. Commas, semicolons, and parentheses beside formatted words now wrap together with their words across paragraphs, blockquotes, and tables.

Release: [v1.1.5 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.5).

## 1.1.4 — 2026-12-02

Fix Paste License in the Mardo Pro panel, including after your trial ends. The license field can now be clicked and displays your pasted certificate correctly so you can install your existing license.

Release: [v1.1.4 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.4).

## 1.1.3 — 2026-11-27

Recover an existing Mardo Pro purchase from the Mardo Pro panel, during your trial or after it ends. Choose "Already purchased? Recover license" to retrieve your original license by email.

Purchase and recovery emails now include a license-file attachment with clear import instructions. Purchase receipts survive refresh and offer Retry when delivery is still finalizing or a lookup is interrupted. Recovery explains when to retry or contact support, including gifted licenses and an inaccessible original mailbox.

Your installed license remains verified offline, with no account or device activation.

Release: [v1.1.3 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.3).

## 1.1.2 — 2026-11-27

Copy Markdown into email with the line spacing you see in Mardo. Copied tables now include a readable grid and header, preserve column alignment and every cell, and wrap long descriptions, links, and identifiers to fit the available email width.

Improves list editing: nesting and outdenting keep items on real Markdown levels, move their nested rows with them, and keep ordered runs counting. Return and nesting automatically renumber up to 125 following numbers that were already in order, with a visible prompt to continue on longer lists. You can turn automatic renumbering off in Settings → Editing. Bold and other inline formatting apply to selected words across list rows.

Keeps newly typed code fences visible in Rendered Edit while you work with them.

Launches faster when opening documents containing code.

Reduces repeated document reads while typing and counting tokens. Large deletions retain removed text without copying it, and selecting a large passage no longer freezes the bottom toolbar.

Tells connected AI tools that Follow Live Edits already adopts their file saves, preserves non-overlapping local work, and shows a Conflict when changes overlap.

Release: [v1.1.2 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.2).

## 1.1.1 — 2026-11-13

Fixes Find selecting a search result again after you click elsewhere and type. Typing, Undo, and Redo now keep your editing position while search highlights stay up to date.

Long frontmatter fields now wrap in View and Rendered Edit, including in narrow windows.

Improves macOS custom keyboard shortcut handling when the bottom toolbar is shown or hidden.

Each window now controls its own bottom toolbar visibility. Use View → Show Bottom Toolbar to restore it. Settings → Editing → Show bottom toolbar in new windows chooses the default for future windows. Menus and Settings now distinguish the top toolbar from the bottom toolbar.

Release: [v1.1.1 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.1).

## 1.1.0 — 2026-11-05

Adds bundled Asana Math typography and improves the layout of fractions, radicals, matrices, and other supported math notation. Mathematical colons now have appropriate separator spacing, including "such that" in set-builder notation. Math-note PDF exports fit long formulas and front-matter values to portrait pages and avoid an empty final page.

Command-Return now creates, checks, and unchecks tasks while preserving indentation and the cursor's position in the text. The same action is available from Paragraph → Toggle Task Status in Rendered Edit and Source Code.

Improves cold-launch performance and prevents a crash while composing multiline reference links.

Release: [v1.1.0 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.1.0).

## 1.0.2 — 2026-10-27

Fixes the cursor getting stuck when using Up or Down in Rendered Edit, including below horizontal rules in the welcome document. Arrow keys now reach the adjacent row and preserve the cursor's column across short and blank lines, matching Source Code behavior.

Release: [v1.0.2 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.0.2).

## 1.0.1 — 2026-10-26

Double-click a word and keep dragging to extend the selection by whole words in either direction. Word selection now works across lines and when reversing direction in View, Rendered Edit, Source Code, and Finder Quick Look previews.

This update also fixes ordered-list numbering when indenting or outdenting, preserves line and paragraph breaks when copying rich text, and keeps underscores inside words literal while typing.

Help → Command-Line Tool… can now install or remove the bundled `mardo` command directly, with a choice of installation location and native administrator approval when needed.

Release: [v1.0.1 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.0.1).

## 1.0.0 — 2026-09-30

Mardo 1.0 starts the 14-day Mardo Pro trial on first launch. Editing and Export work immediately, and only local calendar days when you use Mardo count. A small trial reminder stays out of the document's keyboard focus. After the trial, reading, Find, Print, and Timewarp remain free; Editing and Export require Mardo Pro.

Rendered Edit now toggles selected quote lines cleanly, keeps format-bar controls in place as labels change, and leaves typed ordered-list markers literal until you press Space. Command-click opens rendered links with the expected hand cursor. This release also fixes deleted files reappearing unexpectedly, stale targeted opens, and a first-launch crash during Markdown default setup.

Release: [v1.0.0 on GitHub](https://github.com/FloofLogic/mardo/releases/tag/v1.0.0).

## 0.9.28 — public beta

Mardo 0.9.28 displays source newlines as visible line breaks in prose. View, Rendered Edit, Mardo's Finder Quick Look and thumbnail rendering, exported HTML and PDF, and copied text now agree on those line endings. The Markdown file's bytes remain unchanged.

On initial installation, Mardo asks macOS to make it the default app for .md files. If you approve the system request, double-clicking a Markdown file and Quick Look's Open action use Mardo. If you later choose another default app, Mardo leaves that choice alone on updates.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.28.zip).

## 0.9.27 — public beta

Mardo 0.9.27 makes starting a Pro trial return directly to the document you were reading, ready to type or paste. Opening a document no longer interrupts your work with a timed Pro invitation.

When you open a Markdown filename that does not exist yet, Mardo now shows a centered View Only Mode · Blank File prompt without marking the untouched document Edited. You can choose Not Now and ask to start the trial again by clicking the prompt. If another tool creates or updates that file, the same window displays and follows its text without requiring Pro. Any local unsaved draft stays protected when another writer creates the destination.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.27.zip).

## 0.9.26 — public beta

Mardo 0.9.26 keeps list markers when copied content reaches applications that
flatten clipboard HTML, including LinkedIn. Bullets, authored ordered values,
task states, and nested items remain visible instead of depending on the
receiving application to recreate them.

Rendered editing now treats an ordinary hyphen in prose as ordinary text.
Typing words around hyphens no longer leaves the following text highlighted as
unfinished Markdown, while real line-start lists, headings, Setext headings,
and thematic breaks retain their structural behavior.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.26.zip).

## 0.9.25 — public beta

Mardo 0.9.25 adds File → New from Clipboard, turning copied Markdown, rich
text, or plain text into a recoverable untitled draft. Always on Top can now
keep a document above ordinary application windows when you need a persistent
reference.

Native display math is now centered as document typography, and bounded math
fences plus common MDX theorem, lemma, and proof markers read naturally while
unsupported source remains visible.

Copy now offers semantic HTML and rich text before its plain fallback, with
bullets and labeled link destinations retained even in plain text. Rich paste
preserves block structure beneath inline formatting, explicit opens activate
correctly from full-screen windows, and cold launch work has reduced startup
to Mardo's measured native floor.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.25.zip).

## 0.9.24 — public beta

Mardo 0.9.24 restores never-saved drafts after an interrupted process with
their exact text and selection. A first Save safely transfers recovery to the
saved file, while Zen Mode now keeps the window title to the document name
alone.

HTML export now derives its reading rhythm from Mardo's measured native text,
preserves authored blank-line spacing, and matches the app's text smoothing
and accented list markers.

This release also makes Homebrew-installed Finder previews activate reliably.
Launching Mardo repairs stale Quick Look registration without restarting
Finder or disturbing already-correct preview providers.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.24.zip).

## 0.9.21 — public beta

Mardo 0.9.21 adds trackpad pinch zoom anchored under the pointer, Open With
and Command-E handoff to a remembered external editor, and one-step Markdown
link creation when a web URL is pasted over selected text in Rendered Edit.

This release also adds first-launch onboarding and opens `.mdx`, `.mdc`,
`.qmd`, `.rmd`, `.mdtext`, and `.mdtxt` files, including Finder previews.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.21.zip).

## 0.9.17 — public beta

Rendered Edit now routes typing, Return, Backspace, navigation, and structural
editing through one source-owned transaction model. This release fixes input
at concealed Markdown edges, quote continuation and caret alignment, and the
duplicate empty row that could appear while indenting a new list item.

Ordered-list conversion now numbers nested levels independently. Select the
ordered rows you want to repair and choose Paragraph > Renumber Ordered List;
only the selected markers change, the complete repair is one Undo action, and
Mardo never silently rewrites later source.

Copy and paste now preserve more structure across RTF and webpage content,
including headings, lists, links, monospace text, and formatted table cells.
The local AI handoff can read the current selection without activating Mardo,
and revealed destinations use a distinct assistant highlight instead of
pretending to be the user's selection.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.17.zip).

## 0.9.16 — public beta

Mardo now offers a precise AI handoff through the bundled mardo command and
the current local MCP protocol. One-file forms can reveal an exact line,
range, heading, or literal occurrence, and the app acknowledges completion
when an AI-driven open request waits for the document to close.

Settings now includes interface-size controls, and the title bar, toolbar,
format controls, theme checkmarks, numbered lists, and new-document startup
have received focused polish and correctness fixes. The editor's task-list
viewport no longer jumps while checkbox state changes.

This beta also includes the Mardo icon laboratory and refreshed documentation
for AI setup, product behavior, architecture, and the prioritized future
backlog. The public distribution command remains `mardo`; no `md` alias is
included.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.16.zip).

## 0.9.15 — public beta

Finder Quick Look now loads remote images through the same bounded,
cookie-free policy as the app while presenting Markdown immediately instead
of waiting for downloads. Remote images work by default, can be disabled
globally in Settings, and retry cleanly when a preview is reopened after a
transient failure. Finder thumbnails remain network-silent.

Mardo now takes ownership of its exact Quick Look and thumbnail extensions on
every launch, clearing stale registrations and refreshing Finder's document
icons. An automatic update no longer rolls back a valid app when macOS briefly
delays extension registration; the launched app completes the handoff.

Callout icons are now vertically centered with their titles in the editor and
exported PDF.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.15.zip).

## 0.9.14 — public beta

Pasting rich Gmail threads now preserves intended blank lines without stray
backslashes, and Unicode remains intact alongside HTML entities.

Rendered task lists now have compact, rounded, vertically centered checkboxes.
In Rendered Edit they check and uncheck without moving the caret or selection,
and complete-row selection includes the concealed task prefix.

Ordinary table cells now reflow as zoom changes so later columns remain visible
when the table can fit. Mardo's themes, toolbar, headings, code, tables, and
Appearance preview also receive the accepted visual-hierarchy refinements.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.14.zip).

## 0.9.13 — public beta

Mardo now ships its bundled command-line opener as `mardo`. It opens Markdown
paths in the native app while preserving the existing bounded batch validation,
running-app reuse, and first-save behavior. The former Mardo-owned `md` command
is retired; Markdown's `.md` filename extension is unchanged.

Appearance settings now include Core Text font smoothing. It is available as
an explicit preference and is disabled by default.

Download the exact signed and notarized release from
[mardo.app](https://mardo.flooflogic.com/releases/Mardo-0.9.13.zip).

## 0.9.12 — public beta

Rendered editing is more predictable: Terminal pastes retain their physical
lines and bullets, Return before a nested list keeps every authored line
visible, and newly typed Bold, Italic, and Precise closing markers stay visible
until the formatting is committed. The Format menu now correctly says Edit or
Done for the transition it will perform.

List editing, Precise deletion, rendered-link edges, Open Recent ownership, and
standard Mac shortcuts received a broader reliability pass. Command-0 now
returns to Actual Size, and HTML publishing resolves tools through the normal
login-shell PATH.

Paid copies now receive a personal Your Copy ceremony and permanent bookplate
using the authenticated license name and date.

Large-document seeking, searching, and distant scrollbar jumps now avoid
whole-document work and keep their parsing and memory use bounded.

Download the exact release from
[mardo.app](https://downloads.flooflogic.com/mardo/0.9.12/Mardo-0.9.12.zip).

# Mardo

Mardo is a free native macOS Markdown viewer, Finder Quick Look extension, and optional editor from [Floof Logic](https://flooflogic.com/). It renders ordinary local `.md` files (15 Markdown extensions across 9 macOS UTIs) with Core Text and Core Graphics — zero WebView and zero JavaScript in the reader or Quick Look — previews them in Finder with real `⌘C` copy-paste and live reload, follows saves made by coding agents while keeping your unsaved edits, scrubs recent states with Timewarp (`⌘Y`), exposes a local stdio MCP server (`mardo mcp`), and supports isolated JavaScript plugins with zero core overhead. Optional **Mardo Pro** ($29.99 once, offline license, no subscription) adds Rendered/Source editing and deterministic PDF, HTML, academic LaTeX (`.tex`), and semantic NDJSON export.

[mardo.app](https://mardo.app/) · [Free Finder Quick Look](https://mardo.app/quicklook/) · [Claude Code & Timewarp](https://mardo.app/claude-code/) · [Plugins](https://mardo.app/plugins/) · [Benchmarks](https://mardo.app/benchmarks/) · [Quick Look Comparison](https://mardo.app/compare/mac-markdown-quick-look/) · [Pricing](https://mardo.app/pricing/)

This is Mardo's public package, support, security, release, and issue-tracking repository. Mardo's product source is private and is not published here.

## Engineering and benchmarks

Mardo runs on **MarkEngineV3**, its own engine, built by Floof Logic. Its
measured numbers — speed, memory, large-file behavior, and correctness — and a
sourced, dated comparison to the field are published, auditable, in
[ENGINEERING.md](ENGINEERING.md). Every figure names the gate that produced it
and the date, and every change is a visible diff in that file's history.

## Download

Download the current signed and notarized Universal macOS installer
([Mardo.dmg](https://github.com/FloofLogic/mardo/releases/latest/download/Mardo.dmg))
or visit [mardo.app](https://mardo.app/). Mardo requires macOS 14 Sonoma or later.

## Homebrew

Install the current release from the Floof Logic tap:

```sh
brew install --cask flooflogic/tap/mardo
mardo --version
mardo "notes.md"
```

The cask installs the same signed, notarized, Universal `Mardo.app` as the
direct download and exposes only the `mardo` command. The official bare
Homebrew command will be documented only after upstream acceptance.

## npm

Install the dependency-free macOS adapter in a project:

```sh
npm install mardo
npx mardo --version
npx mardo "notes.md"
```

Or install it in a user-owned global npm prefix to expose `mardo` directly.
The package runs no install-time download or lifecycle script. On its first
explicit invocation it reads Mardo's canonical public release record, verifies
the immutable archive's size and SHA-256, verifies the extracted app's
Developer ID identity and notarization, and then runs the same signed native
`mardo` helper used by Homebrew. It does not require Homebrew or an app already
installed in `/Applications`. See [NPM_CONTRACT.md](NPM_CONTRACT.md) for cache,
network, update, removal, and failure behavior.

## AI Coding Agents (Claude Code, OpenAI Codex, Antigravity)

This repository also ships MIT-licensed official agent plugins bundling Mardo's
local stdio MCP server (`mardo mcp`), the `mardo-review` workflow skill, and a
focus-friendly auto-open hook for Markdown files (zero network port, zero cloud
account):

**Claude Code:**

```sh
/plugin install mardo --marketplace FloofLogic/mardo
```

**OpenAI Codex CLI:**

```sh
codex plugin marketplace add FloofLogic/mardo
codex plugin add mardo@flooflogic
```

**Google Antigravity (`agy`):**

```sh
agy plugin install https://github.com/FloofLogic/mardo/tree/main/plugins/mardo-antigravity
```

You can also wire `mardo mcp` with one click from **Mardo → Settings… → AI**.
See [mardo.app/claude-code/](https://mardo.app/claude-code/) and
[mardo.app/mcp/](https://mardo.app/mcp/) for details.

## Support

- [Report a reproducible public bug](https://github.com/FloofLogic/mardo/issues/new/choose).
- Read [SUPPORT.md](SUPPORT.md) before sharing logs or document examples.
- Report security vulnerabilities only through the private route in
  [SECURITY.md](SECURITY.md).

Please do not attach private documents, license data, receipts, credentials, or
other sensitive material to a public issue. Purchase, license, and private-file
help belongs at [support@mardo.app](mailto:support@mardo.app).

## Repository scope

This repository contains reviewed public documentation and package adapters.
The Homebrew definition lives in
[`FloofLogic/homebrew-tap`](https://github.com/FloofLogic/homebrew-tap).
Neither public repository builds, signs, or modifies the private Mardo product.

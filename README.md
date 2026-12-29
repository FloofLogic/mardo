# Mardo

Mardo is a native Mac Markdown editor from [Floof Logic](https://flooflogic.com/) built from scratch on Apple Core Text and Core Graphics (`MarkEngineV3`, zero Electron, zero WebView, and zero JavaScript in the core app). Edit plain local `.md` files (15 Markdown extensions across 9 macOS UTIs) right on the formatted page or in raw Markdown (`⌘/`) over one shared Undo stack, open 50 GiB files in 44.6 MiB RAM, follow and merge live edits from AI coding agents with Timewarp (`⌘Y`), connect 12 local stdio MCP tools (`mardo mcp`), and extend through isolated plugins with zero core overhead. Every download includes a 14-active-use-day trial of full editing and PDF, HTML, academic LaTeX (`.tex`), and semantic NDJSON export; **Mardo Pro** is $29.99 USD once for Mardo 1.x (offline Ed25519 license, no subscription), while reading, Timewarp, plugins, free local MCP tools, and Finder Quick Look stay free forever.

[mardo.app](https://mardo.app/) · [Mardo Pro](https://mardo.app/pro/) · [Benchmarks](https://mardo.app/benchmarks/) · [Mardo vs Typora](https://mardo.app/compare/mardo-vs-typora/) · [Claude Code & Timewarp](https://mardo.app/claude-code/) · [Plugins](https://mardo.app/plugins/) · [Free Finder Quick Look](https://mardo.app/quicklook/) · [Pricing](https://mardo.app/pricing/)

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

# TIA-Agent — Typed-Effect Native Coding Agent in Blood

[![TIA-Agent CI](https://github.com/genson2k/tia-agent/actions/workflows/ci.yml/badge.svg)](https://github.com/genson2k/tia-agent/actions/workflows/ci.yml)
[![Release v0.5.0](https://img.shields.io/github/v/release/genson2k/tia-agent?color=22d3ee&label=release)](https://github.com/genson2k/tia-agent/releases/tag/v0.5.0)
[![Blood v0.0.25](https://img.shields.io/badge/Blood-v0.0.25-e879f9)](https://blood-lang.org/)
[![Tests 83/83](https://img.shields.io/badge/tests-83%2F83%20passed-34d399)](#quickstart-build-from-source)
[![Lint 0/0/0](https://img.shields.io/badge/blood%20lint-0%2F0%2F0-34d399)](#quickstart-build-from-source)

A **5.3 MB single native binary**, zero-GC, capability-safe coding agent built with **[Blood](https://blood-lang.org/) `v0.0.25`** — engineered to surpass [Pi](https://github.com/badlogic/pi-mono) with compile-time effect isolation, formal `pkg/verify` state-machine proofs, true parallel tool & sub-agent swarms, native MCP server + client, automatic wave checkpoints with 1-key undo, and a **62 FPS** spring-physics Cyber-Neon TUI.

See [ARCHITECTURE.md](./ARCHITECTURE.md) for the full design and [CHANGELOG.md](./CHANGELOG.md) for `v0.5.0` release notes.

---

## Highlights

- **Cyber-Neon 60fps Retained-Frame TUI (`--tui`)**: Real-time incremental SSE streaming smoothed by a UTF-8-safe `StreamPacer`, rolling token-rate & live USD `$` cost odometers, SGR mouse wheel + scrollbar thumb drag + drag/double-click/Shift+click selection with OSC 52 copy, fuzzy `/` slash commands, `@file` fuzzy attach popup, and interactive `Up/Down` history.
- **True Parallel Tool Waves (`std.tasks`) + Sandboxed Lua 5.1 VM (`caps: []`)**: Read-Write conflict DAG schedules conflict-free built-ins, external MCP tools, and dynamic Lua tools concurrently with a live multi-lane progress panel and step-metered `before_tool`/`after_tool` veto hooks.
- **Native MCP Server & External MCP Client**: Run `tia --mcp-stdio` to expose TIA as a first-party `pkg/mcp` server, or connect external stdio MCP servers via `.tia/mcp.json` / `--mcp-server name=cmd` (auto-merged into parallel waves).
- **Project Auto-Discovery**: Automatically loads `TIA.md`/`AGENTS.md`, `.tia/plugins/*.lua`, `.tia/skills/*/SKILL.md`, `.tia/mcp.json`, and indexes repo files for `@file` mentions on startup.
- **Built-in Sub-Agent Swarm (`--isolated` Git Worktrees)**: Fan out parallel `tia --rpc` child workers via `/swarm [--isolated]` or the LLM `swarm_delegate` tool — each running in its own `.git/tia-worktrees/` branch with live `/diff`, `/branch-diff` (Git LCA), and `/swarm-merge`.
- **Automatic Wave Checkpoints + Policy Gate + Mid-Flight `Esc` Cancel**: Auto-snapshots files + Git HEAD before every `write`/`edit` wave (`Ctrl+Z` / `u` / `/undo` 1-key rollback), interactive `--policy supervised|auto|full` confirmation modal, and `Esc` to cancel only the active stream/turn without leaving the TUI.
- **Content-Addressed SessionDag & `/compact` + `/model` Hot-Switch**: Persists Merkle-hashed sessions to `.tia/sessions/*.jsonl`, supports O(1) branching/checkout, `/compact` onto a clean summary branch, and live `/model deepseek|claude|gpt|ollama|mock` switching.

---

## Install Prebuilt Binary (`v0.5.0` · Linux x86_64)

Download the verified standalone binary directly from [GitHub Releases](https://github.com/genson2k/tia-agent/releases/tag/v0.5.0) (no Blood toolchain required):

```sh
curl -fsSLO https://github.com/genson2k/tia-agent/releases/download/v0.5.0/tia-linux-x86_64
curl -fsSLO https://github.com/genson2k/tia-agent/releases/download/v0.5.0/SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
chmod +x tia-linux-x86_64
sudo mv tia-linux-x86_64 /usr/local/bin/tia
tia --version   # tia 0.5.0 (Blood v0.0.25 native coding agent)
```

Or via GitHub CLI:

```sh
gh release download v0.5.0 --repo genson2k/tia-agent -p 'tia-linux-x86_64' -p 'SHA256SUMS.txt'
sha256sum -c SHA256SUMS.txt && chmod +x tia-linux-x86_64
```

---

## Quickstart (Build from Source)

```sh
# 1. Fetch verified dependencies, check types, zero-lint gate (0/0/0), and full test suite (83 tests)
blood pkg fetch
blood check
blood lint
blood test

# 2. Build the single native binary (~5.3 MB, zero GC)
blood build tia_cli.main -o ./tia

# 3. Launch modes
./tia --demo                                           # Stepped Cyber-Neon TUI snapshot
./tia --tui                                            # Interactive Cyber-Neon TUI (auto-discovers .tia/*)
./tia --tui --policy supervised --isolated             # Supervised approval modal + isolated git worktree swarms
./tia --mcp-stdio --plugin plugins/example_audit.lua   # Native MCP JSON-RPC stdio server
./tia --print "inspect workspace" --mock               # Single-shot headless turn
./tia --rpc                                            # Headless NDJSON worker loop
```

### Key CLI Flags

| Flag | Description |
|---|---|
| `--tui [--prompt <txt>]` | Launch interactive Cyber-Neon TUI with live SSE streaming |
| `--policy <supervised\|auto\|full>` | Interactive approval gate for risky tool calls (default: `full`) |
| `--isolated` | Run `/swarm` & `swarm_delegate` workers in isolated Git worktrees |
| `--mcp-stdio` | Expose TIA built-ins, Lua tools, and checkpoint undo as a native MCP server |
| `--mcp-server <name=cmd>` | Connect an external stdio MCP server (repeatable; complements `.tia/mcp.json`) |
| `--plugin <file.lua>` / `--skill <file.md>` | Load extra Lua plugin or `SKILL.md` (complements `.tia/plugins` & `.tia/skills`) |
| `--session <path.jsonl>` / `--new-session` | Configure or reset persistent `SessionDag` JSONL file |
| `--model <name>` / `--base-url <url>` / `--protocol <openai\|anthropic>` / `--mock` | Provider configuration (auto-detects `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `FW_API_KEY` + `FIREWORKS_*`) |

### Interactive Slash Commands & Shortcuts

- **Navigation & Editing**: `i` Type · `Esc` Cancel active turn (or Browse mode when idle) · `Ctrl+Z` / `u` Undo last edit/write wave · `Ctrl+K` Command Palette · `Ctrl+B` Branch Drawer · `@query` + `Tab` Attach repo file
- **Slash Commands**: `/model`, `/compact`, `/policy`, `/swarm [--isolated]`, `/swarm-merge`, `/swarm-clear`, `/diff`, `/branch-diff`, `/undo`, `/checkpoints`, `/branch`, `/checkout`, `/branches`, `/tools`, `/mcp`, `/skills`, `/session`, `/quit`

---

## Real-PTY Benchmark (`110×32`, Live Fireworks DeepSeek)

Measured in a real POSIX PTY (`110×32`) against live `deepseek-v4p1-flash-1214-ultrafast` with the native `./tia` binary:

| Scenario | p50 FPS | p95 FPS | Highlights |
|---|---:|---:|---|
| Live SSE + Parallel Tool Waves + Checkpoints | **62.0 FPS** | **61.4 FPS** | 60fps `StreamPacer`, 1-key `Ctrl+Z` rollback verified on disk |
| 3-Worker Parallel `tia --rpc` Swarm | **61.9 FPS** | **61.4 FPS** | **881 ms** wall time vs 2,494 ms sequential (**2.83× speedup**) |
| 2-Worker `--isolated` Git Worktree Swarm | **62.0 FPS** | **61.5 FPS** | **987 ms** parallel edit + auto-commit + LCA `/branch-diff` + `/swarm-merge` |
| External MCP Client + Auto-Discovery + `@file` | **61.9 FPS** | **60.4 FPS** | **2 ms** external MCP tool call in parallel with `read` |
| `--policy supervised` Approval Modal | **61.9 FPS** | **60.8 FPS** | Zero blocked frames while waiting for user `[a]/[l]/[d]` |

---

## Workspace Crates

| Crate | Capabilities (`caps`) | Responsibility |
|---|---|---|
| `crates/tia_core` | `[]` | Content-addressed `SessionDag` (Merkle hash, O(1) branching, LCA, JSONL), Read-Write Conflict DAG Scheduler (Kahn waves), Context Budget Optimizer, `pkg/verify` Model-Checked FSM |
| `crates/tia_motion` | `[]` | Closed-form Spring Physics (`pkg/motion`), rolling `SmoothCounter`, UTF-8-safe `StreamPacer`, orbital/neon spinners, eighth-block meters |
| `crates/tia_dynamic` | `[]` | Sandboxed step-metered Lua 5.1 `PluginHost` (`pkg/lua`), `SKILL.md` fuzzy matcher (`pkg/fuzzy`), reactive `EventBus` |
| `crates/tia_llm` | `[.Clock, .Fs, .Net, .Process, .Random, .Scheduler]` | OpenAI Chat & Anthropic Messages codecs, zero-copy SSE parser, cancellable `stream_http_cancellable`, `LlmProvider` (`Http`, `Scripted`, `Mock`) |
| `crates/tia_tools` | `[.Fs, .Process, .Env]` | 3-Tier Fuzzy/Anchored Atomic Multi-Hunk Patch Engine (`pkg/diff` + `pkg/fuzzy`), windowed `read`, `write`, regex `grep`, fuzzy `find`, ring-buffered `bash` |
| `crates/tia_tui` | `[.Env, .Tty, .Stdio, .Clock, .Scheduler]` | Cyber-Neon retained-frame TUI (`pkg/tui`), cost `$` & token odometers, wave/swarm monitors, approval modal, `@file` & `/` popups, mouse + OSC 52 clipboard |
| `crates/tia_cli` | entry binary `tia` | `AgentRuntime`, parallel wave & isolated worktree swarm orchestrators, native `--mcp-stdio` server + external MCP client, checkpoints, policy gate, model/cost manager |

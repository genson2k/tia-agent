# Changelog

All notable changes to **TIA-Agent** are documented in this file.

## [0.5.0] — 2026-12-28

First full-featured public release of **TIA-Agent** built with **Blood `v0.0.25`** (`5.3 MB` single native Linux x86_64 binary, zero GC, **83/83 tests**, **0/0/0 `blood lint`**, GitHub Actions CI green).

### Added
- **7-Crate Typed-Effect Architecture**:
  - `tia_core` (`caps: []`): Content-addressed Merkle `SessionDag` (O(1) branching, LCA, JSONL), Read-Write Conflict DAG Scheduler (Kahn parallel waves), Token-Weighted Context Budget Optimizer, and `pkg/verify` model-checked `AgentFsm`.
  - `tia_tools` (`caps: [.Fs, .Process, .Env]`): 3-Tier Fuzzy/Anchored Atomic Multi-Hunk Patch Engine (`pkg/diff` + `pkg/fuzzy`), windowed `read`, atomic `write`, `pkg/regex` `grep`, fuzzy `find`, and ring-buffered `bash`.
  - `tia_llm`: OpenAI Chat Completions & Anthropic Messages codecs, zero-copy incremental SSE parser, cancellable `stream_http_cancellable`, and `service LlmProvider` (`Http`, `Scripted`, `Mock`).
  - `tia_motion` (`caps: []`): Closed-form damped harmonic spring choreographer (`pkg/motion`), `SmoothCounter` odometers, UTF-8-safe `StreamPacer`, orbital/neon spinners, and eighth-block progress bars.
  - `tia_dynamic` (`caps: []`): Step-metered sandboxed Lua 5.1 `PluginHost` (`pkg/lua`), `SKILL.md` frontmatter parser + fuzzy matcher, and reactive `EventBus`.
- **62 FPS Cyber-Neon TUI (`--tui`)**:
  - Real-time incremental SSE streaming smoothed at 60fps (`62.0 FPS p50 / 61.5 FPS p95` in real `110×32` POSIX PTY).
  - Full SGR 1006 mouse support: wheel spring-scroll, click-to-select cards, 1:1 scrollbar thumb drag, drag-to-select, double-click word / triple-click line select, Shift+click extend, and OSC 52 clipboard copy.
  - Real `tui.TextInputState` prompt composer with `Up/Down` history, fuzzy `/` slash command popup, `@file` fuzzy attach popup (`Tab`/`Enter`), and automatic `.tia/sessions/*.jsonl` save/resume.
  - Live rolling token-rate and USD `$` cost odometers on the header (`CostSync`), `/model` hot-switching (`deepseek`, `claude`, `gpt`, `gpt-4o`, `ollama`, `mock`), and active `/compact` onto a clean summary branch.
- **True Parallel Waves, Sandboxed Plugins & External MCP Client**:
  - Conflict-free built-in tools and external MCP tools run concurrently via `std.tasks.for_n_bounded` with a live multi-lane wave progress panel and Lua `before_tool` veto / `after_tool` hooks.
  - Native MCP stdio server (`--mcp-stdio` via first-party `pkg/mcp` + `pkg/mcp/stdio`) exposing built-in, Lua plugin, and checkpoint tools.
  - External MCP stdio client (`.tia/mcp.json` + `--mcp-server <name=cmd>`) merging external tools (`mcp__<server>__<tool>`) directly into parallel waves.
  - Project auto-discovery of `TIA.md` / `AGENTS.md`, `.tia/plugins/*.lua`, `.tia/skills/*/SKILL.md`, `.tia/mcp.json`, and workspace file index.
- **Isolated Git Worktree Sub-Agent Swarms & Safety Controls**:
  - Built-in parallel sub-agent orchestrator (`/swarm [--isolated]` + LLM `swarm_delegate` tool) spawning `tia --rpc` child workers in isolated `.git/tia-worktrees/` branches with live `/diff`, `/branch-diff` (Git LCA), and `/swarm-merge` (**2.83×** real speedup on 3-worker Fireworks swarm).
  - Automatic pre-wave file/Git checkpoints before every `write`/`edit` wave with 1-key `Ctrl+Z` / `u` / `/undo` rollback and `/checkpoints` inspection.
  - Interactive `--policy supervised|auto|full` confirmation modal (`[a]` Allow once / `[l]` Always allow / `[d]` Deny) and mid-flight `Esc` cancellation of active SSE streams/turns without exiting the TUI.
- **CI & Release Packaging**:
  - GitHub Actions workflow (`.github/workflows/ci.yml`) running `blood pkg fetch`, `blood check`, `blood lint`, `blood test`, native build, and CLI/MCP smoke checks.
  - Prebuilt `tia-linux-x86_64` binary + `SHA256SUMS.txt` published under GitHub Release `v0.5.0`.

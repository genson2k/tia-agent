# TIA-Agent — Typed-Effect Incremental Coding Agent in Blood

A lightweight (~4.4 MB native binary, zero-GC), capability-safe, extensible coding agent built with **[Blood](https://blood-lang.org/) `v0.0.25`** — designed to surpass [Pi](https://github.com/badlogic/pi-mono) in memory safety, deterministic testing, parallel tool scheduling, fuzzy multi-hunk editing, sandboxed Lua extensibility, and spring-physics terminal UI motions.

See [ARCHITECTURE.md](./ARCHITECTURE.md) for the full architecture, data structures, algorithms, design patterns, and Cyber-Neon UI motion choreography.

## Quickstart

```sh
# 1. Check & run all 60 tests (unit, MemFs, headless TUI, Lua sandbox, pkg/verify model checks)
blood check
blood test

# 2. Build single native binary (~4.4 MB, zero GC)
blood build tia_cli.main -o ./tia

# 3. Try modes
./tia --version
./tia --demo                                                       # Stepped Cyber-Neon TUI snapshot
./tia --tui                                                        # Live interactive Cyber-Neon TUI
./tia --print "inspect workspace" --mock --plugin plugins/example_audit.lua
printf '{"cmd":"status"}\n{"cmd":"branch","name":"feat/neon"}\n{"cmd":"quit"}\n' | ./tia --rpc
```

## Workspace Crates

| Crate | Capabilities (`caps`) | Responsibility |
|---|---|---|
| `crates/tia_core` | `[]` | Content-addressed Session DAG (Merkle hash, O(1) branching, LCA, JSONL), Read-Write Conflict DAG Scheduler (Kahn parallel waves), Token-Weighted Context Budget Optimizer, `pkg/verify` Model-Checked Agent FSM |
| `crates/tia_motion` | `[]` | Closed-form Spring Physics choreographer (`pkg/motion`), smooth telemetry counters, UTF-8-safe velocity-smoothed `StreamPacer`, orbital/neon spinners, sub-cell progress bars |
| `crates/tia_dynamic` | `[]` | Sandboxed step-metered Lua 5.1 Plugin Host (`pkg/lua`), dynamic `SKILL.md` fuzzy matcher (`pkg/fuzzy`), reactive `EventBus` |
| `crates/tia_llm` | `[.Clock, .Fs, .Net, .Process, .Random, .Scheduler]` | OpenAI Chat & Anthropic Messages codecs, incremental zero-copy SSE parser + delta assembler, `service LlmProvider` (`Http`, `Scripted`, `Mock`) |
| `crates/tia_tools` | `[.Fs, .Process, .Env]` | 3-Tier Fuzzy/Anchored Atomic Multi-Hunk Patch Engine (`pkg/diff` + `pkg/fuzzy`), windowed `read`, atomic `write`, `pkg/regex` `grep`, fuzzy `find`, ring-buffered `bash`, capability-gated `ToolRegistry` |
| `crates/tia_tui` | `[.Env, .Tty, .Stdio, .Clock, .Scheduler]` | Cyber-Neon retained-frame TUI (`pkg/tui`), animated header & drawer, diff preview, fuzzy command palette, headless `tui.TestApp` suite |
| `crates/tia_cli` | entry binary `tia` | `AgentRuntime`, NDJSON `--rpc` swarm worker, `--demo`, `--tui`, `--print`, E2E tests |

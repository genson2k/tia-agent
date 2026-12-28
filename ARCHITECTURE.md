# TIA-Agent — Typed-Effect Incremental Coding Agent in Blood

> **Design & Orchestration:** Antigravity (Gemini Neon)  
> **Implementation Swarm:** Pi (`deepseek-v4p1-flash-1214-ultrafast`)  
> **Language & Toolchain:** [Blood](https://blood-lang.org/) `v0.0.25` (Native, Zero-GC, Compile-Time Memory Safety, Typed Effects)

---

## 1. Executive Vision: Why TIA Surpasses Pi

[Pi](https://github.com/badlogic/pi-mono) proved that a **minimal, radically modular** coding agent beats bloated monolithic IDE agents. However, Pi is fundamentally constrained by its TypeScript/Node.js runtime:

| Axis | Pi (`pi-coding-agent`, Node/TS) | **TIA-Agent (`tia`, Blood v0.0.25)** |
|---|---|---|
| **Runtime & Footprint** | Node.js / V8 (~40–100 MB RSS, ~150–400 ms cold start, GC pauses) | Single native binary, **zero GC**, sub-10 ms startup, arena-scoped memory |
| **Security & Capability Isolation** | Ambient authority — any tool or extension can access `fs`, `child_process`, `net`, `env` | **Compile-time `caps` & `needs` effects**: `tia_core`, `tia_dynamic`, and `tia_motion` declare `caps: []` — enforced by compiler |
| **Determinism & Testing** | Fragile mocks / real temp dirs | **`provide { std.sys.MemFs, LlmProvider.Mock, std.tasks.Tasks.Deterministic }`**: 100% deterministic in-memory end-to-end tests + **`pkg/verify` formal model checking** |
| **Session Persistence** | Flat JSONL with parent IDs | **Content-Addressed Arena Session DAG** (Merkle hash chaining, O(1) branching, O(depth) LCA branch diffing, time-travel checkout) |
| **File Editing (`edit`)** | Exact substring replacement (fragile to indentation/CRLF drift) | **3-Tier Fuzzy/Anchored Atomic Multi-Hunk Patch Engine** (Exact -> Normalized Whitespace -> Fuzzy Anchor with confidence margin + atomic rollback + `pkg/diff` unified diff) |
| **Tool Concurrency** | Sequential / basic per-file mutation queue | **Read-Write Conflict Dependency DAG + Kahn Topological Waves** (concurrent reads & disjoint-file writes, automatic read/write serialization on same path, shell barriers) |
| **Context Management** | Threshold truncation + LLM compaction | **Token-Weighted Utility Knapsack + Recency Decay + Progressive Tool Skeletonization** before resorting to LLM summarization |
| **Dynamic Extensibility** | Unsandboxed TypeScript eval via `jiti` | **Pure-Blood Sandboxed Lua 5.1 VM (`pkg/lua`, `caps: []`, step-metered `lua.Limits`, SipHash-hardened)** + dynamic `SKILL.md` fuzzy loader + typed EventBus middleware |
| **Terminal UI & Motion** | Differential string rendering, static spinners | **Retained-frame integer cell grid (`pkg/tui`) + Fenwick-tree `VList` + Closed-form Spring Physics (`pkg/motion`)** — 60fps springs, continuous decimal Odometer telemetry, smooth token pacing, animated drawers & diff reveals |

---

## 2. Layered Workspace Architecture & Capability Isolation

TIA is structured as a **7-crate Blood workspace** forming a strict DAG with zero circular dependencies and least-privilege `caps` per crate:

```mermaid
graph TD
    CLI["tia_cli<br/>(entry: tia, RPC, AgentRuntime)"]
    TUI["tia_tui<br/>(caps: Env, Tty, Stdio, Clock, Scheduler)"]
    MOTION["tia_motion<br/>(caps: NONE — pure springs & choreography)"]
    DYN["tia_dynamic<br/>(caps: NONE — sandboxed Lua 5.1 + Skills + EventBus)"]
    LLM["tia_llm<br/>(caps: Net, Clock, Fs, Random, Scheduler)"]
    TOOLS["tia_tools<br/>(caps: Fs, Process, Env)"]
    CORE["tia_core<br/>(caps: NONE — Session DAG, Scheduler, Budget, FSM + verify)"]

    CLI --> TUI
    CLI --> MOTION
    CLI --> DYN
    CLI --> LLM
    CLI --> TOOLS
    CLI --> CORE
    TUI --> MOTION
    TUI --> CORE
    DYN --> CORE
    LLM --> CORE
    TOOLS --> CORE
```

### Crate Responsibilities

1. **`tia_core` (`caps: []`)** — Pure domain model, algorithms, data structures, and `pkg/verify` model-checked invariants. Zero I/O, zero FFI.
2. **`tia_tools` (`caps: [.Fs, .Process, .Env]`)** — Capability-gated tool registry, 3-tier atomic patch engine (`pkg/diff` + `pkg/fuzzy`), fast regex grep (`pkg/regex`), windowed file reader, atomic writer, and ring-buffered shell runner.
3. **`tia_llm` (`caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler]`)** — `service LlmProvider` effect interface, OpenAI Chat Completions & Anthropic Messages wire codecs, zero-copy incremental SSE frame parser, and exponential-backoff retry.
4. **`tia_dynamic` (`caps: []`)** — Zero-capability sandboxed Lua 5.1 plugin runtime (`pkg/lua`), dynamic tool & hook registration, `SKILL.md` frontmatter parser + fuzzy trigger matcher (`pkg/fuzzy`), and priority middleware `EventBus`.
5. **`tia_motion` (`caps: []`)** — Neon UI motion choreography engine over `pkg/motion`: spring-animated drawers/modals/toasts, continuous decimal `Odometer` telemetry, kinetic spinners, shimmer pulses, and token-stream velocity smoother.
6. **`tia_tui` (`caps: [.Env, .Tty, .Stdio, .Clock, .Scheduler]`)** — Retained-frame Neon TUI over `pkg/tui`: Cyber-Neon Ink palette, animated telemetry header, virtualized chat/tool stream, diff card preview, context budget bar, branch tree overlay, fuzzy command palette, and headless `tui.TestApp` suite.
7. **`tia_cli` (entry binary `tia`)** — Composes all layers into `AgentRuntime` (interactive TUI mode, `--print` single-shot mode, `--rpc` NDJSON swarm mode, `--demo` animated UI showcase, `--plugin <file.lua>`).

---

## 3. Core Data Structures

### 3.1 Content-Addressed Arena Session DAG (`tia_core::session_dag`)
Instead of a fragile linked list or flat mutable array, sessions are stored in a dense arena (`Vec<SessionNode>`) indexed by typed `NodeId(u64)`:

- **Merkle Content Hash:** Every node computes a 64-bit FNV-1a (or BLAKE3) content hash over `(parent_hash || role || kind || payload || timestamp_bucket)` enabling structural deduplication and tamper-evident branch identity.
- **O(1) Branching & Time-Travel:** Switching branches or creating a fork only updates `head: NodeId` and appends to `branches: Map<str, NodeId>` — zero message copying!
- **O(depth) Lowest Common Ancestor (LCA):** Walks parent pointers with depth alignment to compute minimal diffs between any two conversation branches for branch-summary injection.
- **Append-Only JSONL Codec:** Serializes/deserializes the entire DAG deterministically without mutating history.

### 3.2 Read-Write Conflict Dependency Graph (`tia_core::scheduler`)
When a model turn requests $N$ tool calls $[c_0, c_1, \dots, c_{N-1}]$, each call declares its `ResourceAccess`:
- `ReadOnly(path)` — shared read lock on canonicalized path
- `Write(path)` — exclusive write lock on canonicalized path
- `Barrier` — global synchronization fence (e.g., arbitrary shell execution)
- `Pure` — zero shared resource conflict (e.g., pure Lua computation)

We track `last_writer: Map<str, u64>` and `readers_since_write: Map<str, Vec<u64>>` in $O(N)$ time to emit a minimal conflict DAG:
- **RAW (Read-After-Write):** `Read(p)` depends on `last_writer[p]`
- **WAR (Write-After-Read):** `Write(p)` depends on all `readers_since_write[p]`
- **WAW (Write-After-Write):** `Write(p)` depends on `last_writer[p]`
- **Barrier Fence:** `Barrier` depends on all prior un-fenced nodes; all subsequent nodes depend on the latest `Barrier`.

### 3.3 Token-Weighted Context Budget & Ring-Buffer Truncator (`tia_core::context_budget`)
- **Estimated Token Counter:** Fast O(len) UTF-8 byte/word heuristic calibrated for code (~3.5 chars/token for code, ~4.0 for prose).
- **Utility Scoring:** Each node $i$ gets a score:
  $$U(i) = w_{\text{role}} \cdot \frac{1}{1 + \lambda \cdot \text{age}(i)} \cdot (1 + \text{pin\_bonus}(i) + \text{relevance}(i))$$
- **Head+Tail Ring Preservation:** Oversized tool outputs keep the first $H$ lines and last $T$ lines with an explicit `... [omitted K lines / B bytes] ...` marker, preserving both stack-trace headers and final exit diagnostics.

### 3.4 Retained-Frame Cell Grid & Fenwick `VList` (`pkg/tui` + `tia_tui`)
- Packed 16-byte cell grid with damaged-row diff encoding and scroll-band detection (`pkg/terminal`).
- Variable-height message/tool stream uses `tui.VList` (Fenwick tree / Binary Indexed Tree) for $O(\log N)$ offset-to-item lookup and smooth pixel-like row scrolling.

---

## 4. Core Algorithms

### 4.1 3-Tier Fuzzy/Anchored Atomic Multi-Hunk Patch Algorithm (`tia_tools::patch_engine`)
Pi's `edit` tool fails whenever the LLM slips a single trailing space or indents by 2 spaces instead of 4. TIA solves this with a deterministic 3-tier matcher:
1. **Tier 1 (Exact Unique Match):** Searches for `old_text`. If matched once, apply immediately; if matched $>1$ times, fail with `AmbiguousMatch { count, lines }` unless `replace_all: true`.
2. **Tier 2 (Normalized Whitespace / Line-Ending Match):** Normalizes `\r\n` -> `\n` and trims line-end whitespace (and optionally common indentation delta), re-indenting `new_text` to match the file's actual indentation and restoring the file's original CRLF/LF convention.
3. **Tier 3 (Fuzzy Anchor Match):** Splits into line windows of length $L \in [|old|-1, |old|+1]$ and computes normalized similarity via `pkg/fuzzy` + character bigram Dice coefficient. Accepts **only** if:
   - Best score $\ge 0.85$ (configurable), AND
   - Margin over second-best window $\ge 0.10$ (prevents silent mis-edits!).
4. **Atomic Multi-Hunk Validation:** For multi-hunk patches, every hunk is resolved and checked for non-overlapping byte spans *before* mutating the buffer. Generates a unified diff via `pkg/diff.format_unified` for immediate TUI preview and audit logging.

### 4.2 Topological Wave Execution (`tia_core::scheduler`)
Kahn's algorithm partitions the conflict DAG into parallel execution **waves**:
- Wave $k$ contains all ready tool calls with `in_degree == 0`.
- All calls inside Wave $k$ are mutually conflict-free and execute concurrently via structured concurrency (`std.tasks`).
- Only after Wave $k$ joins does Wave $k+1$ begin.

### 4.3 Formal State-Machine Verification (`tia_core::state_machine` + `pkg/verify`)
Using Blood's native model checker (`pkg/verify`), we exhaustively verify safety invariants across every reachable state of `AgentFsm`:
- **Inv 1 (No Invalid Transitions):** Tool execution can only start from `WaitingTools` and never concurrently with `StreamingLlm`.
- **Inv 2 (Mutual Exclusion):** No two active tool slots may hold conflicting locks (`Write` vs `Read`/`Write` on the same resource, or any task alongside a `Barrier`).
- **Inv 3 (Bounded Retries & Liveness):** Every active turn can always reach a terminal state (`Settled`, `Failed`, or `Cancelled`) with zero leaked locks.
- **Inv 4 (Compaction Safety):** Context compaction never drops pinned system instructions or active tool-call/result pairs.

### 4.4 Incremental SSE Frame & Delta Assembler (`tia_llm::sse`)
A pure byte-level state machine (`SseParser`) that ingests arbitrary chunk sizes without allocating intermediate full-stream strings:
- Handles `\r\n\r\n` and `\n\n` event boundaries across chunk splits.
- Parses `event:`, `data:`, `id:` fields and `[DONE]` sentinels.
- Reassembles streamed OpenAI `delta.tool_calls` JSON fragments and Anthropic `content_block_delta` (`text_delta`, `thinking_delta`, `input_json_delta`) into typed `StreamEvent`s.

---

## 5. Design Patterns (Blood-Idiomatic)

1. **Effect-Driven Service/Layer DI (`needs` / `provide`):**
   - `service LlmProvider` cleanly abstracts live HTTP streaming (`LlmProvider.Http`) from deterministic test replays (`LlmProvider.Mock`).
   - File tools declare `needs { std.sys.Fs }` and run unchanged under `std.sys.Fs` in production or `std.sys.MemFs` in tests!
2. **Typed Middleware Chain & Reactive EventBus:**
   - Every lifecycle transition emits typed `AgentEvent`s (`TurnStart`, `TokenDelta`, `ThinkingDelta`, `ToolWaveStart`, `ToolCallBefore`, `ToolCallAfter`, `ContextCompacted`, `TurnSettled`).
   - Interceptors can observe, annotate, transform arguments, or veto (`Deny { reason }`) before execution.
3. **Capability-Sandboxed Host Bridge (`tia_dynamic`):**
   - Lua 5.1 plugins run in a `caps: []`, step-limited (`max_steps`), SipHash-hardened VM.
   - Host functions (`tia_log`, `tia_kv_get`, `tia_kv_set`, `tia_register_tool`, `tia_register_hook`, `tia_register_command`) are explicitly bridged through a `lua.Host` layer — plugins cannot escape the sandbox!
4. **TEA (The Elm Architecture) + Headless Test Harness:**
   - `TuiState` is updated solely via `TuiMsg` (`UserSubmit`, `StreamDelta`, `ToolUpdate`, `MotionTick`, `ToggleDrawer`, `PaletteQuery`, `BranchSwitch`).
   - `draw(s, mut v)` is a pure projection onto `tui.View<TuiMsg>`, verified headlessly with `tui.TestApp`.

---

## 6. Neon UI & Spring-Physics Motion Design (`tia_motion` + `tia_tui`)

### 6.1 Cyber-Neon Ink Aesthetic
Inspired by Blood's crisp editorial contrast and Neon terminal craft:
- **Canvas Ground:** Deep Obsidian `#09090B` / Slate `#111217` (zero visual clutter)
- **Primary Signal:** Electric Cyan `#22D3EE` (active focus, streaming cursor, primary indicators)
- **Accent / Reasoning:** Plasma Magenta `#E879F9` (thinking trace, swarm orchestration, Lua plugins)
- **Success / Diff Add:** Acid Emerald `#34D399`
- **Danger / Diff Del:** Crimson Rose `#FB7185`
- **Budget / Caution:** Solar Amber `#FBBF24`

### 6.2 Motion Choreography Specifications (Powered by `pkg/motion`)

Every motion uses **closed-form damped harmonic springs** (`motion.Spring`, `motion.Value`, `motion.retarget`) so interrupting a motion mid-flight preserves exact position AND velocity — zero jarring snaps!

| UI Element | Motion Primitive | Token / Physics | Visual Behavior |
|---|---|---|---|
| **Telemetry Counters** (tokens/s, context %, elapsed ms) | `motion.Odometer` | Continuous rolling wheels | Smooth decimal transitions instead of jumping numbers |
| **Command Palette / Modal** | `motion.POP.enter` / `exit` | Underdamped crisp spring | Scales/expands height smoothly from center with dimmed backdrop |
| **Side Drawer** (Branch Tree / Plugin Inspector) | `motion.GLIDE` / `SNAP` | Critically damped spring | Slides cleanly between `0..drawer_width` cols with zero overshoot |
| **Token Stream Pacer** | Exponential velocity smoother | Adaptive drain rate | Smooths choppy 200ms SSE network bursts into steady 60fps reading flow |
| **Thinking / Wave Execution** | `motion.Pulse` + Orbital Braille | Harmonic phase wave (`0..1`) | Breathing neon phase bar + multi-lane wave progress indicators |
| **Diff Hunk Preview** | Staggered `motion.ease_at` | `motion.crisp` per-hunk delay | Hunks cascade open smoothly when a patch completes |
| **Toast Notifications** | Spring slide + hold + exit ease | `motion.SNAP` -> `motion.exit` | Glides in from top-right edge, rests, and dismisses smoothly |

---

## 7. Swarm Orchestration Topology

Per the user's directive (**Antigravity Gemini Neon** = Architecture, Data Structures, Algorithms, UI Motions & Orchestration; **Pi DeepSeek** = Parallel Swarm Implementation):

- **Wave 1 (Parallel Core Foundations — 4 Pi DeepSeek Workers):**
  - `worker-core`: Implements `crates/tia_core` (types, Session DAG, Context Budget, RW Conflict Scheduler, Agent FSM + `verify` model checks)
  - `worker-motion`: Implements `crates/tia_motion` (Spring choreographer, Odometer telemetry, Token stream pacer, Neon pulses/spinners + tests)
  - `worker-dynamic`: Implements `crates/tia_dynamic` (Sandboxed Lua 5.1 PluginHost, `SKILL.md` parser + fuzzy matcher, EventBus + example plugin + tests)
  - `worker-llm`: Implements `crates/tia_llm` (OpenAI/Anthropic codecs, incremental SSE parser, `service LlmProvider` + HTTP/Mock layers + tests)
- **Wave 2 (Parallel Tools & Neon TUI — 2 Pi DeepSeek Workers):**
  - `worker-tools`: Implements `crates/tia_tools` (ToolRegistry, 3-tier Fuzzy/Anchored Patch Engine, FS tools, Regex grep, Ring-buffered shell + `MemFs` tests)
  - `worker-tui`: Implements `crates/tia_tui` (Cyber-Neon theme, animated header/odometer, VList stream, diff card, context meter, branch overlay, command palette, `tui.TestApp` tests)
- **Wave 3 (Integration, Runtime & Verification — Pi DeepSeek + Neon Lead Review):**
  - `worker-cli`: Implements `crates/tia_cli` (`AgentRuntime`, structured concurrency wave executor, NDJSON RPC swarm mode, `--demo`, `--print`, end-to-end tests)
  - **Neon Lead Verification:** `blood check`, `blood test`, `blood lint`, `blood build`, end-to-end CLI smoke test + architecture audit!

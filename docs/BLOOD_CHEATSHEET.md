# Blood v0.0.25 Cheat Sheet for TIA-Agent Swarm Workers

> **Always run:** `export PATH="$HOME/.local/blood:$PATH"` before calling `blood`.
> **Inner loop:** `cd /content/work/tia-agent && blood test <crate_name>` (e.g. `blood test tia_core`).
> **Check exact package signatures:** `cat /content/work/tia-agent/docs/sigs/<pkg>.txt` or `blood show <sym> --sig`.

## Critical Blood v0.0.25 Syntax Rules (DO NOT VIOLATE)

| WRITE THIS | DO NOT WRITE |
|---|---|
| `namespace tia_core` at top of every file in crate | `mod foo` / `package foo` |
| `// line comments only` | `/* block comments */` (syntax error!) |
| `pub fn`, `pub struct`, `pub enum`, `priv fn` | bare top-level items |
| `let x: u64 = 0` then `x += 1` (all `let` are mutable!) | `let mut x = 0` (syntax error!) |
| `@derive(Copy, Eq, Show)` or `@derive(std.Json)` | `copy struct`, `#[derive(...)]` |
| `f(mut x)`, `f(move x)` at call site (dot calls auto-mut) | `f(x)` for `mut`/`move` params |
| `fn f(x: T) -> U needs { S } fails { E }` | `needs`/`fails` before `-> U` |
| `s.len()`, `v.len()`, `m.len()` | `s.len` |
| `v.get_view(i)`, `v.get_cloned(i)` (`v[i]` traps on OOB) | `v.get(i)?` unless handling `NotFound` |
| `.Some(x)`, `.None`, `.Ok(x)`, `.Err(e)` | `Option::Some(x)` (`::` does NOT exist! Use `.`) |
| `if x is .Some(v) { ... }` / `let .Some(v) = x else { return }` | `if let Some(v) = x` |
| `for i in 0..n { ... }`, `for x in xs { ... }` | C-style `for (;;)` |
| `loop (i: u64 = 0) { if i >= n { break }; continue(i + 1) }` | `recur(...)` |
| `match x { .A => 1, .B(v) if v > 0 => v, _ => 0 }` | `match` without braces |
| `xs.filter { x => x > 0 }` | `\|x\| x > 0` |
| `"hello $name (${a + b})"` | `format!(...)` or `"$u.age"` |
| `s.push(other)` (mutates `s`) | `s + other` (no `+` on `str`!) |
| `x.to_u64()`, `x.to_i64()`, `x.to_f64()`, `x.to_u8()` | `x as u64` (`as` does NOT exist!) |
| `std.u64.MAX`, `fail .BadInput` | `u64::MAX` |
| `try { f()? } catch { E { .. } => fallback }` or `f() ?? fallback` | `catch { _ => () }` (lint warning) |
| `provide { std.sys.MemFs } { ... }` | `region { ... }` |
| `r#test`, `r#region`, `r#recur` (reserved keywords!) | naming a var/field `test`, `region`, `recur` |
| No trailing `;` on statements (only separate multiple on one line) | C/Rust semicolons everywhere |

## Ownership & Borrowing Quick Rules
- Function parameters **borrow** by default (`x: str`, `v: Vec<T>`).
- Pass `mut x: T` to mutate caller's variable; caller writes `foo(mut x)`.
- Pass `move x: T` to transfer ownership; caller writes `foo(move x)`.
- `Vec.push(move item)`, `Map.insert(move k, move v)`, `Option.Some(move v)` take owned values! If reusing a non-Copy value (like `str` or struct without `@derive(Copy)`), call `.clone()` (NEVER `.copy()`).
- To move out of a `mut` field or variable: `std.mem.take(mut x)` or `std.mem.replace(mut x, move new_val)`.
- Closures stored in variables/structs MUST be non-capturing `fn(T) -> U`. Closures passed directly to a function parameter `T -> U` may capture locals.

## Common Stdlib Signatures
- **`str`**: `.len() -> u64`, `.byte(u64) -> u8`, `.is_empty() -> bool`, `.starts_with(str) -> bool`, `.ends_with(str) -> bool`, `.contains(str) -> bool`, `.find(str) -> u64 fails { NotFound }`, `.find_from(str, u64) -> u64 fails { NotFound }`, `.push(str)` (mut), `.trim() -> str`, `.split(str) -> Vec<str>`, `.lines() -> Vec<str>`, `.replace(str, str) -> str`, `.clone() -> str`, `s[a..b]` (view str, UTF-8 boundary!).
- **`std.text`**: `join(Vec<str>, str) -> str`, `show<T: Show>(T) -> str`, `push_u64(mut s: str, u64)`, `push_i64(mut s: str, i64)`, `from_utf8(Vec<u8>) -> str fails { Malformed }`, `from_utf8_slice([u8]) -> str fails { Malformed }`.
- **`std.bytes.Bytes`**: `Bytes.new()`, `Bytes.with_capacity(u64)`, `.len()`, `.view_of() -> [u8]`, `.push_byte(u8)`, `.push_str(str)`, `.push_bytes([u8])`, `.push_u64(u64)`, `.push_i64(i64)`, `.clear()`, `.to_str() -> str fails { Malformed }`, `Bytes.into_vec(move b) -> Vec<u8>`.
- **`Vec<T>`**: `[]`, `Vec.new<T>()`, `Vec.with_capacity<T>(u64)`, `.len()`, `.is_empty()`, `.push(move x)`, `.pop() -> T fails { NotFound }`, `.clear()`, `.get_view(u64) -> Option<view T>`, `.get_cloned(u64) -> Option<T>`, `.view_of() -> [T]`, `.slice(u64, u64) -> Vec<T>`, `.sort_by((T, T) -> Ordering)`.
- **`Map<K, V>`**: `Map.new<K, V>()`, `.insert(move k, move v)`, `.remove(K) -> Option<V>`, `.len()`, `.contains(K) -> bool`, `.lookup(K) -> Option<V>`, `.get_view(K) -> Option<view V>`, `.keys_view() -> [K]`.
- **`Set<T>`**: `Set.new<T>()`, `.insert(move x) -> bool`, `.remove(T) -> bool`, `.contains(T) -> bool`, `.len()`, `.items_view() -> [T]`.
- **`std.num`**: `parse_u64(str)`, `parse_i64(str)`, `parse_f64(str)`, `min(move a, move b)`, `max(move a, move b)`, `clamp(move x, move lo, move hi)`.
- **`std.json`**: `@derive(std.Json)`, `std.json.encode<T: std.Json>(T) -> str`, `std.json.decode<T: std.Json>(str) -> T fails { std.json.Bad }`, `std.json.Cursor.new([u8])`.
- **`std.sys.Fs`** (`needs { std.sys.Fs }`, testable with `provide { std.sys.MemFs }`): `read_text(str)`, `read(str)`, `write(str, Vec<u8>)`, `std.sys.write_text(str, str)`, `list(str)`, `exists(str)`, `make_dir_all(str)`.
- **`test`**: `test "description" { ... }` (tests automatically allow `?` without `fails` clause; put in `*_tests.blood` or inline).

## Workflow for Workers
1. Read `ARCHITECTURE.md` and `docs/sigs/<relevant_pkg>.txt` before coding.
2. Implement ONLY files inside your assigned crate directory.
3. Iterate with `export PATH="$HOME/.local/blood:$PATH" && cd /content/work/tia-agent && blood test <your_crate>` until 100% pass.
4. Run `blood check crates/<your_crate>` to verify zero compiler/effect/capability errors.

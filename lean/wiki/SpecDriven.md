---
type: BigQuery Table
title: Specdriven
description: Overview of a spec driven project where the spec & infrastructure are based on Lean
resource: https://gemini.google.com/app/5bc6c0e7b4eecab7
tags: []
status: stable
generated: { by: human:mwoodpatrick, at: 2026-12-30T14:14:54Z }
---

Combining **Lean 4** with **Spec-Driven Development (SDD)** is a natural fit
because Lean's type system, dependent types, and Verso documentation framework
let you make your specifications _compiler-checked_ rather than just static
Markdown prose.

A practical blueprint for setting up a Lean 4 project built around SDD—drawing
on the conventions from your existing notes—looks like this:

## 1. Project Initialization & Layout

Use `lakefile.toml` (the modern default, faster to parse and easier for AI
agents to edit safely) unless you need custom C/FFI compilation or Lake facets.
Initialize the project with `lake new <name>` (or `lake init` inside an existing
directory) and separate human docs, agent guardrails, formal specs, and
implementation:

```text
my-lean-project/
├── lakefile.toml          # Dependencies (e.g., Verso, Mathlib) & build targets
├── lean-toolchain         # Pinned Lean 4 version for reproducible builds
├── lake-manifest.json     # Locked dependency commits (commit this to Git)
├── README.md              # Human front door: setup, quickstart, build commands
├── AGENTS.md              # Global invariants & workflow rules for AI agents
├── specs/                 # SDD layer (if using Markdown/OpenSpec/Spec Kit)
│   ├── constitution.md    # Non-negotiable architectural & verification rules
│   └── changes/           # Delta specs (ADDED / MODIFIED / REMOVED)
└── src/
    ├── Spec/              # Executable/formal Lean 4 contracts (types, theorems)
    ├── Impl/              # Production Lean 4 implementation
    └── Docs/              # Optional Verso #doc literate narratives

```

### 2. Three Layers of "Spec" in a Lean 4 Project

Instead of relying solely on prose that can drift from the code, you can layer
your specifications so the Lean kernel enforces them:

- **Layer 1: Prose & Delta Specs (`AGENTS.md` + `specs/` or OpenSpec)** Keep
  `README.md` strictly for human quickstart instructions, and put repo-wide
  invariants in `AGENTS.md`. For feature work, use incremental delta specs (such
  as **OpenSpec**'s `openspec/specs/` and `openspec/changes/`) so agents only
  load and modify the blast radius of a given feature.

- **Layer 2: Formal Contracts in Lean (`src/Spec/`)** Translate the requirements
  from your delta spec into Lean 4
  **structures, inductive types, typeclass signatures, and theorem statements**
  (leaving proofs as `sorry` initially if doing contract-first design). This
  fixes the _what_—data invariants, state transitions, and API boundaries—before
  any implementation is written.

- **Layer 3: Literate Implementation (`src/Impl/` or Verso)** Implement the
  functions and proofs against `src/Spec/`. If you use **Verso** (`#doc`), you
  can weave narrative rationale and verified `lean` blocks into the same source
  files, and optionally export plain Markdown (e.g., via an AST walker like
  `export-md`) if external AI tools need `.md`.
  context.

### 3. The SDD + Lean Verification Loop

Put these exact rules in your `AGENTS.md` so any coding agent (such as OpenCode
or `codecompanion.nvim`) stays honest:

1. **Draft the Delta Spec:** Define functional requirements, edge cases, and
   out-of-scope boundaries in `specs/changes/<feature>/`.

1. **Encode the Contract in Lean:** Add or update the corresponding types and
   theorem statements in `src/Spec/`.

1. **Implement to Satisfy the Typechecker:** Write the code and proofs in
   `src/Impl/` until there are no unintended `sorry`s.

1. **Verify Automatically:**

- `lake build` — confirms all modules, embedded Verso blocks, and
  cross-references elaborate cleanly.

- `lake check` — verifies proofs rely only on standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).

- `lake exe export-md` _(if using Verso)_ — regenerates Markdown bundles for
  downstream agents.

5. **Promote the Spec:** Fold the completed delta back into your canonical spec
   directory.

### 4. Recommended `AGENTS.md` Starter Rules

```markdown
# AGENTS.md

## Build & Verification Commands

- Full build & type-check: `lake build`
- Check a single file: `lake env lean <path/to/File.lean>`
- Verify axioms (no hidden `sorryAx`): `lake check`

## Spec-Driven Development Invariants

1. **Contract first:** Never modify `src/Impl/` for a new feature until its
   behavior is specified in `specs/changes/<feature>/` and its type signatures /
   theorem statements exist in `src/Spec/`.
2. **No silent `sorry`:** Stable specs and merged `src/Impl/` modules must
   elaborate with zero `sorry`s unless explicitly marked `draft`.
3. **Single source of truth:** Keep build/architecture rules here; keep
   `README.md` focused on human quickstart setup.
4. **Never hand-edit generated artifacts:** Edit `.lean` sources directly, not
   build outputs under `.lake/` or `out/md/`.
```

______________________________________________________________________

For a greenfield project where
**Lean 4 is the authoritative specification layer** and production code is
generated or verified in a target language (Lean, Rust, Lua), the cleanest
architecture separates the **small, human-owned spec** from the
**untrusted/generated target implementation** and enforces alignment through
automated gates.

### 1. Recommended Repository Layout

Start with `lakefile.toml` (the default in modern Lake, faster to parse and
easier for agents to edit cleanly) and pin `lean-toolchain` (for example, to
Lean `4.36.0`).

```text
my-project/
├── lakefile.toml          # Build targets: Spec, Codegen, Model/Checker executables
├── lean-toolchain         # Pinned Lean 4 version (e.g., leanprover/lean4:v4.36.0)
├── lake-manifest.json     # Locked dependency commits
├── README.md              # Human quickstart & build instructions
├── AGENTS.md              # Repo invariants & strict path-protection rules
├── spec/                  # HUMAN-OWNED: Small, reviewable Lean 4 specifications
│   ├── Types.lean         # Core domain types, state, and invariants
│   ├── Semantics.lean     # Reference model / transition functions
│   └── Theorems.lean      # Golden theorems / properties any impl must satisfy
├── codegen/               # OPTIONAL: Lean 4 metaprogramming / AST emitters
│   ├── Common.lean        # Target-agnostic IR or AST lowered from Spec
│   ├── EmitRust.lean      # Emits Rust structs/traits/stubs from IR
│   └── EmitLua.lean       # Emits Lua modules/tables/validators from IR
├── target/                # PRODUCTION CODE (Lean, Rust, Lua)
│   ├── rust/              # Cargo crate (if targeting Rust)
│   └── lua/               # Lua modules (if targeting Lua)
├── verify/                # CHECKERS & DIFFERENTIAL HARNESSES
│   ├── ModelExe.lean      # Executable oracle wrapping spec/Semantics.lean
│   ├── EnvAudit.lean      # Fail-closed axiom allowlist (no sorryAx / custom axioms)
│   └── replay.sh          # Re-checks proofs with leanchecker
└── gates/                 # CI / pre-commit scripts enforcing spec integrity

```

### 2. Two Patterns for Going from Lean Spec → Target Code

Depending on how much of the target language you want Lean to _emit_ directly
versus _verify_, most teams combine one or both of these approaches:

- **Pattern A: Lean-Hosted Code Generation (`codegen/` → `target/`)** Define a
  small, typed domain-specific IR inside Lean, prove properties about the
  IR/transformations in `spec/`, and write a Lake executable
  (`lake exe codegen`) that emits target files into `target/rust/` or
  `target/lua/`.

- _Best for:_ Data schemas, protocol messages, state machines, config/policy
  engines, and Lua scripting layers (such as Weston's `lua-shell` scripts).

- _Why it works well:_ You keep a single source of truth; updating `spec/` and
  re-running `lake exe codegen` regenerates the boilerplate and boundary
  validators deterministically.

- **Pattern B: The Spec Layer + Differential / Proof Gates (especially for
  Rust)** When target code needs idiomatic performance, FFI, or agent-written
  logic that is too complex for a simple emitter, keep `spec/` as a small
  executable Lean model and compile it into a CLI oracle
  (`lake build model-exe`).

- Drive the target implementation (`target/rust/` or `target/lua/`) and the Lean
  oracle with the same randomized command sequences (differential/property-based
  testing via `proptest` or Lua tests).

- For high-assurance Rust modules, you can also translate Rust to Lean using
  tools like **Charon + Aeneas** and prove that the translated code satisfies
  `spec/Theorems.lean`.

- If targeting **Lean itself**, `target/` is simply another Lean library that
  imports `spec/` and implements the contract directly with zero `sorry`s.

### 3. Minimal `lakefile.toml` Starter

```toml
name = "my-project"
version = "0.1.0"
defaultTargets = ["Spec", "Codegen", "model-exe"]

[[lean_lib]]
name = "Spec"
srcDir = "spec"

[[lean_lib]]
name = "Codegen"
srcDir = "codegen"

[[lean_exe]]
name = "codegen"
root = "codegen.Main"

[[lean_exe]]
name = "model-exe"
root = "verify.ModelExe"

```

_(If you later need to compile C/FFI wrappers directly inside Lake or add custom
build facets for Rust/Cargo, you can switch to `lakefile.lean`.)_

### 4. Core `AGENTS.md` Rules & Verification Gates

When using AI coding agents to generate target code against a Lean spec, put the
following gates in `AGENTS.md` and CI so agents cannot silently weaken the spec
to make a build pass:

1. **Protect `spec/`:** Mark `spec/` as human-owned; agents may read it and
   propose changes separately, but should not edit `spec/` while implementing
   `target/`.
1. **Audit axioms:** Run an environment audit / `leanchecker` pass confirming
   proofs only depend on standard axioms (`propext`, `Classical.choice`,
   `Quot.sound`) with no `sorryAx` or custom `implemented_by` bypasses.
1. **Require clean regeneration:** For `codegen/` outputs, CI should re-run
   `lake exe codegen` and fail if `git diff` is non-empty.
1. **Run the differential oracle:** Execute target tests (e.g., `cargo test` or
   Lua test runner) wired against `model-exe`.

______________________________________________________________________

Which target language are you planning to start with (**Lean**, **Rust**, or
**Lua**)? I can sketch a concrete `spec/` → `codegen/` → `target/` vertical
slice (e.g., a tiny state machine or protocol type) and the matching
`lakefile.toml` targets for it.

______________________________________________________________________

Here is a minimal, end-to-end **Lean 4 Spec → Codegen → Rust** vertical slice
using a tiny state machine (`GateState`: `Closed` / `Open` with a `Command`
transition).

It gives you:

1. A small, human-owned Lean specification and proven invariant in `spec/`.
1. A deterministic Lean code generator in `codegen/` that emits
   `target/rust/src/generated.rs`.
1. A Cargo crate in `target/rust/` that consumes the generated code and runs
   differential tests against a Lean oracle (`verify/ModelExe.lean`).

______________________________________________________________________

### 1. `lakefile.toml`

```toml
name = "gate-sdd"
version = "0.1.0"
defaultTargets = ["Spec", "Codegen", "codegen", "model-exe"]

[[lean_lib]]
name = "Spec"
srcDir = "spec"

[[lean_lib]]
name = "Codegen"
srcDir = "codegen"

[[lean_exe]]
name = "codegen"
root = "codegen.Main"

[[lean_exe]]
name = "model-exe"
root = "verify.ModelExe"

```

______________________________________________________________________

### 2. The Specification Layer (`spec/Gate.lean`)

Human-owned, minimal, and free of `sorry`s.

```lean
namespace Spec

inductive GateState where
  | closed
  | open
  deriving Repr, DecidableEq

inductive Command where
  | unlock
  | lock
  deriving Repr, DecidableEq

def step (s : GateState) (c : Command) : GateState :=
  match s, c with
  | .closed, .unlock => .open
  | .open,   .lock   => .closed
  | s,       _       => s

/-- Golden invariant: locking always leaves the gate closed. -/
theorem lock_always_closed (s : GateState) :
    step s .lock = .closed := by
  cases s <;> rfl

/-- Golden invariant: unlock is idempotent. -/
theorem unlock_idempotent (s : GateState) :
    step (step s .unlock) .unlock = step s .unlock := by
  cases s <;> rfl

end Spec

```

______________________________________________________________________

### 3. The Rust Code Generator (`codegen/Main.lean`)

Generates idiomatic Rust enums and the `step` function straight from Lean into
`target/rust/src/generated.rs`. In larger projects, you would lower a Lean
AST/IR into Rust; here we emit the module directly to keep the slice readable.

```lean
import Spec.Gate

def emitRust : String :=
  "// @generated by `lake exe codegen` from spec/Gate.lean. DO NOT EDIT.\n\n" ++
  "#[derive(Debug, Clone, Copy, PartialEq, Eq)]\n" ++
  "pub enum GateState {\n" ++
  "    Closed,\n" ++
  "    Open,\n" ++
  "}\n\n" ++
  "#[derive(Debug, Clone, Copy, PartialEq, Eq)]\n" ++
  "pub enum Command {\n" ++
  "    Unlock,\n" ++
  "    Lock,\n" ++
  "}\n\n" ++
  "pub fn step(state: GateState, cmd: Command) -> GateState {\n" ++
  "    match (state, cmd) {\n" ++
  "        (GateState::Closed, Command::Unlock) => GateState::Open,\n" ++
  "        (GateState::Open, Command::Lock) => GateState::Closed,\n" ++
  "        (s, _) => s,\n" ++
  "    }\n" ++
  "}\n"

def main : IO Unit := do
  IO.FS.createDirAll "target/rust/src"
  IO.FS.writeFile "target/rust/src/generated.rs" emitRust
  IO.println "Wrote target/rust/src/generated.rs"

```

______________________________________________________________________

### 4. The Differential Oracle (`verify/ModelExe.lean`)

Allows Rust's `cargo test` to run identical command sequences through the
compiled Lean model and compare outputs.

```lean
import Spec.Gate

def parseState : String → Option Spec.GateState
  | "closed" => some .closed
  | "open"   => some .open
  | _        => none

def parseCmd : String → Option Spec.Command
  | "unlock" => some .unlock
  | "lock"   => some .lock
  | _        => none

def fmtState : Spec.GateState → String
  | .closed => "closed"
  | .open   => "open"

def main (args : List String) : IO UInt32 := do
  match args with
  | [sStr, cStr] =>
    match parseState sStr, parseCmd cStr with
    | some s, some c =>
      IO.println (fmtState (Spec.step s c))
      return 0
    | _, _ =>
      IO.eprintln s!"invalid args: {sStr} {cStr}"
      return 2
  | _ =>
    IO.eprintln "usage: model-exe <closed|open> <unlock|lock>"
    return 1

```

______________________________________________________________________

### 5. Target Rust Crate (`target/rust/`)

**`target/rust/Cargo.toml`**

```toml
[package]
name = "gate-rs"
version = "0.1.0"
edition = "2021"

```

**`target/rust/src/lib.rs`**

```rust
pub mod generated;
pub use generated::{step, Command, GateState};

#[cfg(test)]
mod tests {
    use super::*;
    use std::process::Command as Proc;

    fn oracle_step(s: GateState, c: Command) -> GateState {
        let s_arg = match s { GateState::Closed => "closed", GateState::Open => "open" };
        let c_arg = match c { Command::Unlock => "unlock", Command::Lock => "lock" };
        let out = Proc::new("../../.lake/build/bin/model-exe")
            .args([s_arg, c_arg])
            .output()
            .expect("run lake build model-exe first");
        assert!(out.status.success());
        match String::from_utf8_lossy(&out.stdout).trim() {
            "closed" => GateState::Closed,
            "open" => GateState::Open,
            other => panic!("unexpected oracle output: {other}"),
        }
    }

    #[test]
    fn matches_lean_oracle_all_transitions() {
        for s in [GateState::Closed, GateState::Open] {
            for c in [Command::Unlock, Command::Lock] {
                assert_eq!(step(s, c), oracle_step(s, c));
            }
        }
    }
}

```

______________________________________________________________________

### 6. Build & Verification Loop

Run these in order (and put them in your CI script / `AGENTS.md`):

```bash
# 1. Build Spec, Codegen, and the Lean oracle
lake build

# 2. Regenerate target/rust/src/generated.rs
lake exe codegen

# 3. Verify Rust matches the Lean spec oracle
cargo test --manifest-path target/rust/Cargo.toml

# 4. Gate: ensure generated.rs wasn't hand-edited
git diff --exit-code target/rust/src/generated.rs

```

When you later swap the hand-written `step` string in `codegen/Main.lean` for a
real **Lean IR → Rust AST emitter** (so `Spec.step` itself is reflected and
emitted rather than duplicated), the exact same
`lake build && lake exe codegen && cargo test` gate continues to protect both
layers.

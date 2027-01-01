---
type: Concept
title: Verso Flow
description: "Workflow for managing my LLM wiki using docs in Verso/Lean format"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:21:14Z }
---

# Flow

## Directory Structure

second-brain/
├── lakefile.toml # Declares verso dependency & build targets
├── AGENTS.md # Concise steering rules & invariants for AI agents
├── Brain.lean # Root #doc entry point / index (table of contents)
├── Brain/
│ ├── Concepts/ # Evergreen conceptual notes & mental models
│ ├── Proofs/ # Formalized theorems, exercises, & verified snippets
│ ├── Specs/ # Project constitutions, delta specs, & ADRs
│ └── Journal/ # Chronological logs, experiments, & drafts
└── static/ # Images, diagrams, & custom assets

### AGENTS.md

Here is a concise, practical `AGENTS.md` template tailored to the Verso +
AI-XF/OKF `second-brain` repository structure discussed earlier. It gives coding
agents the exact build commands, metadata invariants, and boundaries they need
without duplicating human quickstart prose from `README.md`.

````markdown
# AGENTS.md

## Repository Purpose
This repository (`second-brain`) is a Git-tracked Lean 4 + Verso knowledge base.
Authoritative source files live in `Brain/` as `.lean` `#doc` modules. Generated
OKF/AI-XF Markdown bundles and HTML output are build artifacts and must not be
edited directly.

## Directory Layout
- `Brain.lean` — Root `#doc` entry point and table of contents.
- `Brain/AIXF.lean` — Typed schema definitions (`DocType`, `DocStatus`, `LinkRel`, `Actor`, `TypedLink`).
- `Brain/Concepts/` — Evergreen conceptual notes and mental models.
- `Brain/Proofs/` — Formalized theorems, exercises, and verified snippets.
- `Brain/Specs/` — Project constitutions, delta specs, and ADRs.
- `Brain/Journal/` — Chronological logs, experiments, and drafts.
- `static/` — Images, diagrams, and static assets.
- `dist/okf/` — Generated AI-XF v0.6 / OKF v0.3 Markdown output (do not hand-edit).

## Build & Verification Commands
Run all checks from the repository root:
- Build and type-check all Verso notes and embedded Lean code:
  `lake build`
- Check a single file during iteration:
  `lake env lean Brain/Concepts/<File>.lean`
- Regenerate the OKF/AI-XF Markdown bundle (if configured as a Lake target):
  `lake build okf`

## Authoring Invariants
1. **Single source of truth:** Edit `.lean` files under `Brain/`, never generated
   files under `dist/okf/`.
2. **Metadata block (`%%% ... %%%`):** Every note imported into `Brain.lean`
   must include valid `Brain.AIXF` metadata:
   - `type`: one of `.concept`, `.spec`, `.proof`, `.playbook`, `.journal`
   - `status`: one of `.draft`, `.stable`, `.deprecated`
   - `id`: immutable `urn:ai-xf:<type>:<slug>` string (never rename an existing `id`)
   - `links`: typed edges (`dependsOn`, `replaces`, `contradicts`, `cites`)
   - `created` / `updated`: ISO 8601 UTC timestamps
3. **Cross-references:** Use Verso `{ref "..."}[...]` references rather than
   hardcoded `.md` file paths so `lake build` catches broken links.
4. **Verified code blocks:** All ` ```lean ` blocks must elaborate cleanly
   without `sorry` unless explicitly marked as a work-in-progress inside
   `Brain/Journal/` or `status := .draft`.
5. **Module registration:** When adding a new `.lean` file under `Brain/`,
   import it into `Brain.lean` (or the corresponding section index).
6. **Human vs. agent docs:** Do not expand `README.md` with agent instructions;
   keep steering rules concise and scoped to this file.

## Style & Scope Rules
- Keep each file under `Brain/Concepts/` focused on a single atomic concept.
- Preserve existing `id` values and `aliases` when moving or renaming files.
- Never run destructive Git commands (`git push --force`, `git reset --hard`)
  without explicit user confirmation.

````

### lakefile.toml

Here is a complete `lakefile.toml` tailored to the Verso + AI-XF/OKF
`second-brain` repository structure (`Brain.lean`, `Brain/AIXF.lean`,
`Brain/Concepts/`, etc.):

```toml
name = "second-brain"
version = "0.1.0"
defaultTargets = ["brain-site"]

# Pin Verso (adjust `rev` to match your lean-toolchain version)
[[require]]
name = "verso"
git = "https://github.com/leanprover/verso.git"
rev = "main"

# Core library containing Brain.lean, Brain/AIXF.lean, and all note modules
[[lean_lib]]
name = "Brain"
roots = ["Brain"]

# Builds the interactive HTML Verso site from Brain.lean
[[lean_exe]]
name = "brain-site"
root = "Brain"

# Optional: Executable that walks the elaborated Verso AST and emits
# AI-XF v0.6 / OKF v0.3 Markdown files + index.md into dist/okf/
[[lean_exe]]
name = "okf"
root = "Tools.ExportOKF"

```

### Quick Notes on Wiring It Up

- **`lean-toolchain`:** Keep your `verso` dependency `rev` aligned with the Lean
  4 version pinned in your repo's `lean-toolchain` file so `lake update` /
  `lake build` doesn't hit elaboration mismatches.
- **Single `Brain` library:** Declaring `roots = ["Brain"]` lets `Brain.lean`
  import `Brain.AIXF` and all notes under `Brain/Concepts/`, `Brain/Proofs/`,
  `Brain/Specs/`, and `Brain/Journal/`.
- **Export target (`okf`):** If you haven't written `Tools/ExportOKF.lean` yet,
  omit or comment out the `[[lean_exe]] name = "okf"` block until the exporter
  is ready; `lake build` will compile and type-check the `Brain` library and
  `brain-site` target cleanly on its own.

### Brain.md

Here is a complete `Brain.lean` root entry point tailored to your `second-brain`
Verso project (`Brain/AIXF.lean`, `Brain/Concepts/`, `Brain/Proofs/`,
`Brain/Specs/`, `Brain/Journal/`) and matching the `brain-site` executable
declared in `lakefile.toml`:

```lean
import Verso.Genre.Manual
import Brain.AIXF

-- Import atomic note modules (each registers its own #doc chapter/section)
import Brain.Concepts.TrustExpiry
-- import Brain.Proofs.ExampleProof
-- import Brain.Specs.ProjectConstitution
-- import Brain.Journal.Log2026_12

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Brain.AIXF

#doc (Manual) "Second Brain" =>
%%%
type := .spec
status := .stable
id := "urn:ai-xf:spec:second-brain-root"
tag := "index"
aliases := ["root", "table-of-contents"]
created := "2026-12-01T00:00:00Z"
updated := "2026-12-25T07:54:00Z"
reviewedBy := .human "mwoodpatrick"
%%%

A compiler-checked, Git-tracked Lean 4 + Verso knowledge base combining
long-form narrative notes with verified code, specs, and cross-references[cite: 1].

{include 1 Brain.Concepts.TrustExpiry}

-- Uncomment as you add modules:
-- # Proofs
-- {include 2 Brain.Proofs.ExampleProof}
--
-- # Specs
-- {include 2 Brain.Specs.ProjectConstitution}
--
-- # Journal
-- {include 2 Brain.Journal.Log2026_12}

/-- Entry point for the `brain-site` executable in `lakefile.toml`. -/
def main (args : List String) : IO UInt32 :=
  manualMain (%doc Brain) (config := {
    emitTeX := false
    emitHtmlSingle := true
    emitHtmlMulti := true
    extraFiles := [("static", "static")]
  }) args

```

### How It Fits Together

- **Root `#doc` + Module Includes:** Each `.lean` file under `Brain/` is
  imported at the top and pulled into the document tree using Verso's
  `{include <level> <Module>}` directive, giving you native module-level
  composition and compile-time cross-reference checking.
- **Typed Metadata:** The root `%%% ... %%%` block uses `Brain.AIXF` so the
  exporter can also turn `Brain.lean` into the root `dist/okf/index.md`
  manifest.
- **`main` for `brain-site`:** Calling `manualMain (%doc Brain)` compiles your
  entire knowledge base into HTML with `static/` assets copied over—triggered
  directly with `lake build` or `lake exe brain-site`.
- **Incremental Growth:** Keep new files under `Brain/Concepts/`,
  `Brain/Proofs/`, `Brain/Specs/`, or `Brain/Journal/` commented out until they
  elaborate cleanly, then uncomment both the `import` and the corresponding
  `{include ...}` line.

### Example

Here is a complete, paired example showing:

1. A **Verso / Lean 4** source file (`.lean`) using Verso's `%%% ... %%%`
   front-matter metadata block populated with **AI-XF v0.6 / OKF v0.3**
   semantics (stable `id`, `type`, `status`, `aliases`, typed `links`,
   provenance, and expiry/trust fields).
1. The corresponding **generated AI-XF / OKF Markdown** file (`.md`) emitted
   from that Verso document.

*(Note: AI-XF v0.6 is designed as a strict superset of OKF v0.3, so the
generated `.md` below is valid under both parsers.)*

______________________________________________________________________

### 1. Source: `Brain/Concepts/TrustExpiry.lean` (Verso / Lean 4)

In Verso, document-level metadata sits in a `%%% ... %%%` block right after
`#doc (...) "..." =>`, using Lean structure field syntax. Assuming your project
defines a custom genre (or extends `Verso.Genre.Manual`) whose metadata
structure includes AI-XF fields, the compiler validates every key, enum, and
cross-reference at build time:

````lean
import Verso.Genre.Manual
import Brain.AIXF

open Verso.Genre Manual
open Brain.AIXF

#doc (Manual) "Trust Expiry in Agentic Knowledge Graphs" =>
%%%
-- Core OKF v0.3 fields
type := .concept
status := .stable
-- AI-XF v0.6 identity & discovery
id := "urn:ai-xf:concept:trust-expiry-001"
tag := "trust-expiry"
aliases := ["review-decay", "stale-attestation"]
-- Typed relationships (mirrored as Markdown links in body on export)
links := [
  { rel := .dependsOn, target := "urn:ai-xf:concept:okf-bundle-spec" },
  { rel := .replaces,  target := "urn:ai-xf:concept:static-verification-note" }
]
-- Provenance & trust lifecycle
created := "2026-11-12T09:00:00Z"
updated := "2026-12-20T14:30:00Z"
reviewedBy := .human "mwoodpatrick"
expiresAt := some "2027-06-20T00:00:00Z"
sources := ["https://okf.md/tools/"]
%%%

A review stops counting once its underlying artifact or validity window expires.
Rather than treating verification as a permanent boolean, AI-XF tracks explicit
expiration timestamps alongside actor provenance.

# Formal Invariant

```lean
structure Attestation where
  actor : String
  issuedAt : Nat
  ttlSeconds : Nat
  deriving Repr

def isTrusted (a : Attestation) (now : Nat) : Bool :=
  now ≤ a.issuedAt + a.ttlSeconds

theorem expired_not_trusted (a : Attestation) (now : Nat)
    (h : now > a.issuedAt + a.ttlSeconds) :
    isTrusted a now = false := by
  simp [isTrusted, Nat.not_le.mpr h]

````

See {ref "okf-bundle-spec"}[OKF Bundle Specification] for how the root
`index.md` manifest aggregates expiring concepts.

````text

---

### 2. Generated Output: `dist/okf/concepts/trust-expiry.md` (AI-XF v0.6 / OKF v0.3)

Your Lake export executable walks the elaborated Verso AST (`Part`, `Block`, `Inline`, and the typed metadata block), serializes the frontmatter as YAML, lowers Verso `{ref ...}` links into standard Markdown links, and writes plain `.md` files:

```markdown
---
type: concept
status: stable
id: "urn:ai-xf:concept:trust-expiry-001"
title: "Trust Expiry in Agentic Knowledge Graphs"
aliases:
  - review-decay
  - stale-attestation
links:
  - rel: depends_on
    target: "urn:ai-xf:concept:okf-bundle-spec"
    href: "../specs/okf-bundle-spec.md"
  - rel: replaces
    target: "urn:ai-xf:concept:static-verification-note"
    href: "../archive/static-verification-note.md"
provenance:
  created: "2026-11-12T09:00:00Z"
  updated: "2026-12-20T14:30:00Z"
  reviewed_by: "human:mwoodpatrick"
  expires_at: "2027-06-20T00:00:00Z"
  sources:
    - "https://okf.md/tools/"
---

A review stops counting once its underlying artifact or validity window expires.
Rather than treating verification as a permanent boolean, AI-XF tracks explicit
expiration timestamps alongside actor provenance.

## Formal Invariant

```lean
structure Attestation where
  actor : String
  issuedAt : Nat
  ttlSeconds : Nat
  deriving Repr

def isTrusted (a : Attestation) (now : Nat) : Bool :=
  now ≤ a.issuedAt + a.ttlSeconds

theorem expired_not_trusted (a : Attestation) (now : Nat)
    (h : now > a.issuedAt + a.ttlSeconds) :
    isTrusted a now = false := by
  simp [isTrusted, Nat.not_le.mpr h]

````

See [suspicious link removed] for how the root
`index.md` manifest aggregates expiring concepts.

```text

---

### How the Mapping Works
* **Compile-time safety on the Lean side:** Enumerated types like `.concept`, `.stable`, `.dependsOn`, and `.human "mwoodpatrick"` catch typos during `lake build` before an agent ever sees the exported Markdown.
* **Backward compatibility on the Markdown side:** Typed `links` in YAML carry `rel` + `target` for AI-XF agents, while `href` and the inline Markdown link `[OKF Bundle Specification](../specs/okf-bundle-spec.md)` keep plain OKF parsers working with zero custom tooling.
* **Single source of truth for proofs:** The `theorem expired_not_trusted` block is checked by Lean when building `TrustExpiry.lean`, so the exported Markdown snippet stays verified alongside the note.

```

`Brain.AIXF` is a **hypothetical/custom Lean 4 module** I referenced in that
example to illustrate how you would define the AI-XF v0.6 / OKF v0.3 schema
inside your own Verso second-brain Lake project (`Brain/AIXF.lean`). It is
**not** a built-in part of Verso or an existing upstream Lean package.

In that `second-brain/` repository layout (`Brain/Concepts/`, `Brain/Proofs/`,
`Brain/Specs/`, `Brain/Journal/`), `Brain/AIXF.lean` is simply the local module
you would write to hold the Lean types, enums, and helpers for the `%%% ... %%%`
metadata block:

```lean
-- Brain/AIXF.lean
namespace Brain.AIXF

inductive DocType where
  | concept
  | spec
  | proof
  | playbook
  | journal
  deriving Repr, DecidableEq

inductive DocStatus where
  | draft
  | stable
  | deprecated
  deriving Repr, DecidableEq

inductive LinkRel where
  | dependsOn
  | replaces
  | contradicts
  | cites
  deriving Repr, DecidableEq

inductive Actor where
  | human (name : String)
  | process (name : String)
  deriving Repr

structure TypedLink where
  rel    : LinkRel
  target : String
  deriving Repr

end Brain.AIXF

```

### Brain.AIXF

Keeping these definitions in `Brain/AIXF.lean` lets your individual concept
notes (like `Brain/Concepts/TrustExpiry.lean`) `import Brain.AIXF` so the Lean
compiler checks your metadata fields at build time, and gives your Markdown
export script a single, typed schema to serialize into OKF/AI-XF YAML
frontmatter.

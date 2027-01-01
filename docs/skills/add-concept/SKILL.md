---
type: Concept
description: ""
---

# Add-Concept

name: add-concept description: Add a new atomic concept note to the Verso/Lean 4
second-brain repository, register it in Brain.lean, and build the HTML and (if
configured) OKF/AI-XF Markdown outputs

## Add Concept to `second-brain`

Use this workflow whenever adding a new concept note under `Brain/Concepts/`.

### Inputs to Confirm

- **Title:** Human-readable title (e.g.,
  `Trust Expiry in Agentic Knowledge Graphs`)
- **Module name:** PascalCase filename stem (e.g., `TrustExpiry`)
- **Slug:** kebab-case identifier used for `tag` and `urn:ai-xf:concept:<slug>`
- **Content / Lean snippet:** Optional prose and verified Lean 4 code

### Steps

1. **Create `Brain/Concepts/<ModuleName>.lean`:** Use this exact template so
   `Brain.AIXF` metadata stays type-checked and Verso `Manual` parses cleanly:

   ````lean
   import VersoManual
   import Brain.AIXF

   open Verso.Genre Manual
   open Verso.Genre.Manual.InlineLean
   open Brain.AIXF

   def meta<ModuleName> : Brain.AIXF.Metadata := {
     type       := DocType.concept
     status     := DocStatus.draft
     id         := "urn:ai-xf:concept:<slug>"
     aliases    := []
     links      := []
     created    := "<YYYY-MM-DDTHH:MM:SSZ>"
     updated    := "<YYYY-MM-DDTHH:MM:SSZ>"
     reviewedBy := Actor.human "mwoodpatrick"
     expiresAt  := none
     sources    := []
   }

   #doc (Manual) "<Title>" =>
   %%%
   tag := "<slug>"
   %%%

   <Introductory concept. explaining prose the>

   # Formal Invariant

   ```lean
   -- Verified Lean 4 snippet (no `sorry` if status := .stable)

   ````

```text

```

**Parser guardrails:**

- Keep custom AI-XF fields inside
  `def meta<ModuleName> : Brain.AIXF.Metadata := { ... }`, **not** inside
  `%%% ... %%%`.
- Keep only Verso `Manual` fields (such as `tag`) inside `%%% ... %%%`, with
  closing `%%%` at column 0 and no blank lines inside the block.
- Always close ```` ```lean ```` fences with ```` ``` ```` at column 0.
- Never put `--` Lean comments after `#doc ... =>`.

2. **Register in `Brain.lean`:**

- Add `import Brain.Concepts.<ModuleName>` above `#doc`.
- Add `{include 1 Brain.Concepts.<ModuleName>}` inside the `#doc` body.
- Keep commented-out imports above `#doc`, never at the bottom of the file.

3. **Build & Verify:**
   Run from the `second-brain` root:

```bash
lake build
lake check

```

- `lake build` compiles the new note, checks cross-references, and builds
  `brain-site` (HTML).
- `lake check` verifies only standard axioms (`propext`, `Classical.choice`,
  `Quot.sound`) are used.

4. **Export Markdown (if configured):**
   Check `lakefile.toml` for an `okf` executable target. If present, run:

```bash
lake exe okf

```

Do not hand-edit files in `dist/okf/`.

### Completion Checklist

- [ ] `Brain/Concepts/<ModuleName>.lean` created with typed
  `Brain.AIXF.Metadata`
- [ ] `Brain.lean` imports and `{include 1 ...}`s the new module
- [ ] `lake build` passes with zero errors
- [ ] `lake check` accepts the solution

```text

```

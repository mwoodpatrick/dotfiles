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

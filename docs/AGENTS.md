---
type: Concept
description: ""
---

# AGENTS.md

## Repository Purpose

This repository (`second-brain`) is a Git-tracked knowledge base. Concept
files can be either markdown files or Lean 4 + Verso files both require
OKF/AI-XF meta data to be included at the top of the file.
Authoritative source files live in `Brain/` as `.lean` `#doc` modules. Generated
OKF/AI-XF Markdown bundles and HTML output are build artifacts and must not be
edited directly.

## Directory Layout

- `Brain.lean` — Root `#doc` entry point and table of contents.
- `Brain/AIXF.lean` — Typed schema definitions (`DocType`, `DocStatus`,
  `LinkRel`, `Actor`, `TypedLink`, `Metadata`, and `Metadata.toYaml`).
- `Brain/ExportMd.lean` — Pure Verso AST-to-Markdown helpers (`inlineToMd`,
  `blockToMd`, `partToMd`).
- `ExportMd.lean` — CLI entry point for `lake exe export-md` (prepends YAML
  frontmatter via `Metadata.toYaml`).
- `Brain/Concepts/` — Evergreen conceptual notes and mental models.
- `Brain/Proofs/` — Formalized theorems, exercises, and verified snippets.
- `Brain/Specs/` — Project constitutions, delta specs, and ADRs.
- `Brain/Journal/` — Chronological logs, experiments, and drafts.
- `static/` — Images, diagrams, and static assets.
- `out/md/` — Generated AI-XF v0.6 / OKF v0.3 Markdown output (do not
  hand-edit).

## Build & Verification Commands

Run all checks from the repository root:

- Build and type-check all Verso notes and embedded Lean code:
  `lake build`
- Check a single file during iteration:
  `lake env lean Brain/Concepts/<File>.lean`
- Regenerate the OKF/AI-XF Markdown bundle:
 `lake exe export-md`

## Authoring Invariants

1. **Single source of truth:** Edit `.lean` files under `Brain/`, never
   generated files under `out/md/`.
2. **Metadata (`def meta<ModuleName>` vs. `%%% ... %%%`):**
   - Put only Verso `Manual` fields (such as `tag := "<slug>"`) inside
     `%%% ... %%%`.
   - Put `Brain.AIXF.Metadata` in a
     `def meta<ModuleName> : Brain.AIXF.Metadata := { ... }` block **above**
     `#doc`:
     - `type`: one of `DocType.concept`, `.spec`, `.proof`, `.playbook`,
       `.journal`
     - `status`: one of `DocStatus.draft`, `.stable`, `.deprecated`
     - `id`: immutable `urn:ai-xf:<type>:<slug>` string (never rename an
       existing `id`)
     - `links`: typed edges (`LinkRel.dependsOn`, `.replaces`, `.contradicts`,
       `.cites`)
     - `created` / `updated` / `expiresAt`: `Std.Time.DateTime` via
       `zoned("...")`
3. **Cross-references:** Use Verso `{ref "..."}[...]` references rather than
   hardcoded `.md` file paths so `lake build` catches broken links.
4. **Verified code blocks:** All ` ```lean ` blocks must elaborate cleanly
   without `sorry` unless explicitly marked as a work-in-progress inside
   `Brain/Journal/` or `status := DocStatus.draft`. Always close fences at
   column 0, and never place `--` Lean comments after `#doc ... =>`.
5. **Module registration:** When adding a new `.lean` file under `Brain/`:
   - Add `import Brain.<Section>.<ModuleName>` **above** `#doc` in `Brain.lean`.
   - Add `{include 1 Brain.<Section>.<ModuleName>}` inside the `#doc` body in
     `Brain.lean`.
   - Register its `meta<ModuleName>` in `ExportMd.lean` so `lake exe export-md`
     emits YAML frontmatter for it.

## Style & Scope Rules

- Keep each file under `Brain/Concepts/` focused on a single atomic concept.
- Preserve existing `id` values and `aliases` when moving or renaming files.
- Never run destructive Git commands (`git push --force`, `git reset --hard`)
  without explicit user confirmation.

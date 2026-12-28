# second-brain

A Git-tracked knowledge base of [pandoc markdown](Brain/Concepts/Markdown.md) and [Lean](Brain/Concepts/Lean.md) files (using Verso) combining narrative notes with verified code, specs, and cross-references. 
The knowledge base follows the [Zettelkasten](Brain/Concepts/Zettelkasten.md) methodology where each file 
contain only one single, self-contained idea. The start of each files contains
meta data based on [Open Knowledge Format (OKF)](Brain/Concepts/OKF.md) with additional information defined by [AI-XF](Brain/Concepts/AI-XF.md). The knowledge base is referenced in [AGENTS.md](Brain/Concepts/AGENTS.md) so that both humans & AI agents have a clear understanding of the repository what it provides, the concepts it 
models, the relationships between concepts and the conventions it implements.

## Prerequisites

- **Lean 4 / elan** (toolchain pinned in `lean-toolchain`, currently `v4.38.0-rc2`)
- **Neovim + `lean.nvim`** (recommended for authoring, live diagnostics, and Unicode abbreviations)

## Quickstart

Build the library and Verso HTML site from the repository root:

```bash
lake build

```

Verify proofs and axioms with Lean's default kernel:

```bash
lake check

```

Check a single note while editing:

```bash
lake env lean Brain/Concepts/<File>.lean

```

## Repository Layout

```text
second-brain/
├── lakefile.toml            # Declares verso dependency & build targets
├── AGENTS.md                # Steering rules & invariants for AI agents
├── Main.lean                # Executable entry point (manualMain)
├── Brain.lean               # Root #doc entry point & table of contents
├── Brain/
│   ├── AIXF.lean            # Typed AI-XF v0.6 / OKF v0.3 metadata schema
│   ├── Concepts/            # Evergreen conceptual notes & mental models
│   ├── Proofs/              # Formalized theorems, exercises, & verified snippets
│   ├── Specs/               # Project constitutions, delta specs, & ADRs
│   └── Journal/             # Chronological logs, experiments, & drafts
├── static/                  # Images, diagrams, & custom assets
└── dist/okf/                # Generated AI-XF/OKF Markdown bundle (build output)

```

## Adding a New Concept

1. **Create the Lean file** at `Brain/Concepts/<PascalCase>.lean`:
* Import `VersoManual` and `Brain.AIXF`.
* Open `Verso.Genre Manual`, `Verso.Genre.Manual.InlineLean`, and `Brain.AIXF`.
* Define a typed `Brain.AIXF.Metadata` record above `#doc`:
* `type := DocType.concept`
* `status := DocStatus.draft` (or `.stable`)
* `id := "urn:ai-xf:concept:<kebab-slug>"` (immutable once assigned)
* `created` / `updated`: ISO 8601 UTC timestamps
* `reviewedBy := Actor.human "<handle>"`


* Start `#doc (Manual) "<Title>" =>` with a `%%% ... %%%` block containing only built-in `Manual` fields (such as `tag := "<kebab-slug>"`).
* Close every ````lean` code block with ````` at column 0.
* Do **not** place `--` Lean comments after `#doc ... =>` (Verso parses everything after `=>` as prose).


2. **Register the module in `Brain.lean`:**
* Add `import Brain.Concepts.<PascalCase>` at the top with the other imports.
* Add `{include 1 Brain.Concepts.<PascalCase>}` inside the `#doc` body.


3. **Generate HTML and verify:**
```bash
lake build
lake check

```


Running `lake build` compiles the `Brain` library and builds the `brain-site` HTML generator.
4. **Generate AI-XF / OKF Markdown** *(once `Tools/ExportOKF.lean` is wired in `lakefile.toml`)*:
```bash
lake exe okf

```


Never hand-edit generated files under `dist/okf/`.

## Editing in Neovim

Because Verso notes use the `.lean` extension, Neovim detects `filetype=lean` automatically and enables `lean.nvim` diagnostics, Infoview, and backslash Unicode abbreviations (`\to`, `\forall`, `\lam`, `\N`). For comfortable prose editing, enable soft-wrapping in Lean buffers:

```lua
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
```

## For AI Agents

See [`AGENTS.md`](./AGENTS.md) for repository invariants, metadata rules, and build expectations.

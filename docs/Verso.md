---
type: Concept
title: Verso
description: "My Notes on the Verso documentation and literate programming framework"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:15:47Z }
---

# Verso

**Verso** is the Lean 4 documentation and literate programming framework
(written in Lean, saved as `.lean` files using `#doc` / Verso syntax). Because
Verso files are standard `.lean` source files, you edit them in Neovim using
**`lean.nvim`** (the same plugin stack you already use for Lean 4 proofs and
Unicode abbreviations).

## 1. How `lean.nvim` Handles Verso Files

- **LSP & Infoview:** When you open a Verso `.lean` file inside a Lake project
  with `verso` configured in `lakefile.lean`/`lakefile.toml`, `lean.nvim`
  automatically attaches the Lean 4 language server. You get live diagnostics,
  syntax elaboration, go-to-definition, and infoview feedback for embedded Lean
  code blocks (\`\`\`\`lean`) and `#doc\` markup just as in standard Lean files.
- **Unicode Abbreviations:** Backslash abbreviations (`\to`, `\forall`, `\lam`,
  `\N`, etc.) work identically in Insert mode inside Verso prose and code
  blocks—type the abbreviation followed by `<Space>` or `<Tab>`.
- **Filetype Detection:** Because Verso documents use the `.lean` extension,
  Neovim detects them as `filetype=lean` automatically. If you ever open a
  custom-extension Verso file (or want custom indentation/conceal settings for
  prose), you can verify with `:set filetype?` or add a rule via
  `vim.filetype.add()`.

### 2. Practical Editing Tips in Neovim

- **Prose Wrapping & Navigation:** Since Verso files mix long-form prose with
  embedded Lean code, enable soft-wrapping and line-wise navigation for `lean`
  buffers (or toggle it with a keymap when working in Verso docs):

```lua
vim.opt_local.wrap = true
vim.opt_local.linebreak = true

```

- **Building & Previewing Verso Output:** Verso compiles documentation via Lake
  (typically `lake build` or your project's configured Verso generator command).
  You can run it directly from Neovim (`:!lake build`) or delegate build/fix
  loops to your **OpenCode ACP** adapter in `codecompanion.nvim` (`<leader>ac`)
  so it inherits your active Nix/direnv toolchain automatically.

- **Fast Inline Edits / Proof Fills:** If a Verso document contains interactive
  Lean examples or exercises with `sorry`, highlight the block and run your
  inline edit/proof workflow in `codecompanion.nvim` (`<leader>ai` or
  `<leader>ap`) without leaving the buffer.

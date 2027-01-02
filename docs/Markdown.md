---
type: Concept
title: Markdown
description: "Describes the Markdown version and metadata we use in this repo"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-02T13:53:39Z }
---

## Markdown

This knowledge base uses the Pandoc Markdown format. For information on other
Markdown variants see:

[The ultimate markdown cheat sheet for the AI era](https://medium.com/@yugenelee/the-ultimate-markdown-cheat-sheet-for-the-ai-era-15a8d12de439)

### Pandoc Markdown

**Pandoc Markdown** is Pandoc’s extended Markdown dialect designed for technical
writing, academic publishing, and multi-format conversion (HTML, PDF/LaTeX,
DOCX, EPUB, and more). It is based on standard Markdown but adds built-in
extensions so you can write rich, structured documents without dropping down to
raw HTML or LaTeX.

### Formatting & Validating Markdown files

To format and validate the Markdown files we use the rust program
[rumdl](https://github.com/rvben/rumdl) configured in home.nix.

```bash

rumdl check .

# Format files (exits 0 on success, even if unfixable violations remain)
rumdl fmt .

# Auto-fix and report unfixable violations (exits 0 if all fixed, 1 if violations remain)
rumdl check --fix .

# Create a default configuration file
rumdl init
```

The default configuration file (`rumdl.toml`) lives at the repository root
(generated with `rumdl init`). It enables Pandoc‑specific checks such as
fenced‑div validation and citation formatting. See the `rumdl` docs for the full
rule list.

Document Metadata

We use [OKF](OKF.md) with [AI-XF](AI-XF.md) extensions to provide document
metadata as a header to our markdown files. See the header in this document
and the links provided for examples of the metadata and how to specify it.

______________________________________________________________________

#### Using Pandoc Markdown in Neovim

Because Neovim treats `.md` files as standard Markdown, writing
**Pandoc Markdown** comfortably comes down to four pieces: syntax/highlighting,
citation completion, compiling/previewing, and NixOS integration.

##### 1. Syntax & Treesitter Highlighting

Modern Neovim’s `markdown` and `markdown_inline` Treesitter parsers handle
headings, math, links, and YAML frontmatter well. For Pandoc-specific extensions
(`::: {.div}`, `[@key]`, inline footnotes `^[...]`), `render-markdown.nvim` or
`vim-pandoc-syntax` can improve visual rendering in the buffer.

##### 2. Citation Completion (`@key` from `.bib` files)

If you use a `references.bib` file, add a completion source so typing `@`
autocompletes citation keys from your YAML `bibliography:` field or a global
`.bib` file:

- **`cmp-pandoc-references`** (if using `nvim-cmp`) — Reads `bibliography:` from
  the buffer's YAML frontmatter and completes `@citation-key`.
- **`blink-cmp` + `blink-cmp-dictionary` / `pandoc` sources** (if using
  `blink.cmp`).
- **`telescope-bibtex.nvim`** — Fuzzy-search your `.bib` library and insert
  `@key` or `[@key]` directly into the buffer.

##### 3. Compiling & Previewing from Neovim

You can compile the current buffer to PDF/HTML/DOCX directly with `:!` or a
small keymap in `lua/config/keymaps.lua`:

```lua
-- Compile current Pandoc Markdown file to PDF using citeproc
vim.keymap.set("n", "<leader>mp", function()
  local file = vim.fn.expand("%")
  local out = vim.fn.expand("%:r") .. ".pdf"
  vim.cmd("!pandoc " .. vim.fn.shellescape(file) .. " --citeproc -o " .. vim.fn.shellescape(out))
end, { desc = "Pandoc: Build PDF with citations" })

-- Compile to standalone HTML
vim.keymap.set("n", "<leader>mh", function()
  local file = vim.fn.expand("%")
  local out = vim.fn.expand("%:r") .. ".html"
  vim.cmd("!pandoc " .. vim.fn.shellescape(file) .. " -s --citeproc --mathjax -o " .. vim.fn.shellescape(out))
end, { desc = "Pandoc: Build HTML with citations" })

```

If you want automatic recompilation on save, trigger `vim.fn.jobstart` inside a
`BufWritePost` autocommand for `*.md` files so Neovim stays non-blocking.

##### 4. Tip for Your NixOS Setup

Ensure `pandoc` (and `texlive` / `tectonic` if compiling to PDF) is available in
your project's `flake.nix` devShell or Home Manager packages so Neovim inherits
it directly from `$PATH`. If you want to follow links or open local files inside
Neovim, use `gf` for local files and `gx` (with `xdg-utils` or `wslu` on WSL-2)
for external URLs.

### Document format conversion

We use both **MarkItDown** (Microsoft) and **Pandoc** to convert documents into
Markdown. They support different workflows:
**MarkItDown is a one-way LLM ingestion extractor** designed to turn messy
real-world files into clean Markdown for AI prompts/RAG, while
**Pandoc is a universal bidirectional document compiler** that translates
between dozens of structured markup formats via an Abstract Syntax Tree (AST).

______________________________________________________________________

#### Side-by-Side Comparison

| Dimension | MarkItDown (`markitdown`) | Pandoc (`pandoc`) |
|--------------------------------|-------------------------------------------------------------|-----------------------------------------------------------------------------------|
| **Primary Goal** | **AI / LLM context ingestion** (extracting readable Markdown from arbitrary files) | **Universal document conversion** (publishing, typesetting, format‑to‑format translation) |
| **Conversion Direction** | **Many‑to‑One** (Everything → Markdown only) | **Many‑to‑Many** (40+ input formats ↔ 60+ output formats via a typed AST) |
| **Supported Inputs** | PDF, DOCX, PPTX, XLSX, HTML, CSV, JSON, XML, ZIP, EPUB, audio (transcription), images (EXIF/OCR/LLM captioning), YouTube URLs | Markdown (GFM, CommonMark, MultiMarkdown), HTML, LaTeX, DOCX, ODT, EPUB, AsciiDoc, reStructuredText, Org, Typst, MediaWiki, JATS, etc. (**cannot read PDFs** as input) |
| **PDF Handling** | **Built‑in** (extracts text, tables, and structure from `.pdf`) | **Output only** (generates PDFs via LaTeX/Typst/WeasyPrint; cannot parse `.pdf` input) |
| **Spreadsheets & Slides** | **First‑class** (`.xlsx`, `.pptx` → Markdown tables & slide sections) | No native `.xlsx` or `.pptx` *input* reader (only writes `.pptx` output) |
| **Multimodal / Media** | Supports OCR, audio transcription, and optional LLM‑generated image descriptions | Pure text/markup/asset handling (no OCR, audio, or AI captioning) |
| **Structural Fidelity & Customization** | Heuristic extraction tuned for LLM token efficiency; limited formatting/AST control | High structural fidelity; extensible with **Lua filters**, custom writers, templates, CSL citations, and `--wrap=none` |
| **Runtime & Footprint** | Python package (`python3Packages.markitdown`) with heavier optional ML/media dependencies | Standalone compiled Haskell binary (`pkgs.pandoc`), fast startup, zero Python runtime needed |

______________________________________________________________________

#### When to Use Which

| Need | Choose |
|------|--------|
| Extract text from PDFs/Office files → LLM | `markitdown` |
| Convert between markup formats (HTML↔MD, EPUB↔MD) | `pandoc` |
| Generate PDF/LaTeX output with citations | `pandoc` |
| One‑off ingestion without extra tooling | `markitdown` |

##### Use **MarkItDown** when

- **Ingesting non-markup / office files for LLMs or Neovim AI plugins** (e.g.,
  `codecompanion.nvim` using `markitdown` to read a `.pdf`, `.pptx`, or `.xlsx`
  attachment into chat context).
- **You need PDF, Excel, or PowerPoint extraction**, since Pandoc does not read
  `.pdf`, `.xlsx`, or `.pptx` files.
- **You want zero-config "just give me Markdown text"** from mixed archives, web
  pages, or media files.

##### Use **Pandoc** when

- **Converting between structured markup formats** (HTML, EPUB, AsciiDoc, LaTeX,
  Org, reStructuredText, DOCX) into clean GitHub-Flavored Markdown
  (`-t gfm-raw_html --wrap=none`) for your knowledge base or **Verso** pipeline
  (`md_to_verso.py`).

- **Exporting Markdown to publishing formats** (PDF via LaTeX/Typst, DOCX, EPUB,
  HTML, Beamer slides).

- **You need deterministic AST transformations** (stripping raw HTML wrappers,
  rewriting links/headings with Lua filters, or preserving academic citations
  and math blocks cleanly).

______________________________________________________________________

#### Summary Rule of Thumb

- **`markitdown`**: Best as an **AI/RAG extractor** ("get text out of PDFs,
  Office docs, and media into Markdown").
- **`pandoc`**: Best as a **document compiler** ("convert cleanly between
  structured markup formats and publishing outputs").

### References

- **Pandoc User’s Guide (Pandoc’s Markdown):**
  `[https://pandoc.org/MANUAL.html#pandocs-markdown](https://pandoc.org/MANUAL.html#pandocs-markdown)`
  — The authoritative spec for every extension (`yaml_metadata_block`,
  `citations`, `fenced_divs`, `bracketed_spans`, `grid_tables`, `footnotes`,
  `tex_math_dollars`, etc.).

- **Pandoc Citations & CSL (`--citeproc`):**
  `[https://pandoc.org/MANUAL.html#citations](https://pandoc.org/MANUAL.html#citations)`
  — Covers `@key` syntax, BibTeX/BibLaTeX/CSL JSON bibliographies, author
  suppression (`-@key`), and locators (`[@key, p. 42]`).

- **Pandoc Demos & Examples:**
  `[https://pandoc.org/demos.html](https://pandoc.org/demos.html)` —
  Ready-to-run conversion commands across HTML, PDF, DOCX, EPUB, and LaTeX.

- **Lua Filters:**
  `[https://pandoc.org/lua-filters.html](https://pandoc.org/lua-filters.html)` —
  Extending Pandoc Markdown AST transformations using Lua.

  ### Contributing to this guide

  If you notice outdated information or want to add a new tool, edit this file
  in a branch and open a Pull Request. Follow the repository’s contribution
  guidelines (`CONTRIBUTING.md`).

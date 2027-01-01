---
type: Concept
title: Pandoc
description: "My Notes on the Pandoc app"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:14:50Z }
---

# Pandoc

**Yes, [Pandoc](https://pandoc.org/#) is free and open-source software.** Its
source code is publicly hosted on GitHub at
[github.com/jgm/pandoc](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fjgm%2Fpandoc).

It is primarily licensed under the
**GNU General Public License v2.0 or later (GPLv2+)**, with a couple of
permissive exceptions for companion components:

- **Core Pandoc (CLI & Haskell library):** GPL v2 or later (copyleft).
- **`pandoc-types` library:** BSD 3-Clause license (permissive, so readers,
  writers, and filters can be written under other licenses).
- **Data templates (`data/templates`):** Dual-licensed under GPL v2+ or the BSD
  3-Clause license.

If you only invoke Pandoc as an external CLI tool (for example, from a script or
application), your own software does not have to be GPL-licensed; the GPL
requirements typically apply only if you modify Pandoc itself or link directly
against its GPL-licensed Haskell libraries.

## pandoc to verso

**Pandoc does not have a built-in Verso writer** (`-t verso`), because Verso is
a Lean 4 documentation framework whose documents are standard `.lean` source
files using `#doc` syntax rather than a standalone markup format Pandoc targets.

You can still go from any Pandoc-supported input (`.adoc`, `.html`, `.epub`,
`.docx`, `.odt`, etc.) to a Verso `.lean` file in **two steps**: convert to
Markdown with Pandoc first, then wrap/transform that Markdown into Verso.

### Step 1: Convert your source to Markdown with Pandoc

Use `--wrap=none` so paragraphs stay on single lines, and `-t gfm-raw_html` if
you want to strip leftover inline HTML wrappers like `<span>` or `<div>`:

```bash
# Example: from HTML, EPUB, AsciiDoc, or DOCX to Markdown
pandoc input.html -f html -t gfm-raw_html --wrap=none -o note.md
pandoc input.epub -f epub -t gfm --wrap=none --extract-media=./media -o note.md
pandoc input.adoc -f asciidoc -t gfm --wrap=none -o note.md

```

### Step 2: Convert the Markdown to a Verso `.lean` module

Because Verso's `#doc` syntax closely mirrors Markdown, you can run your
`md_to_verso.py` script (from your notebook) to emit a `.lean` module matching
your `second-brain` layout:

```bash
./md_to_verso.py note.md -o Brain/Concepts/MyNote.lean --type concept

```

That script handles the main differences between Markdown and Verso:

- **YAML frontmatter** → `def meta<ModuleName> : Brain.AIXF.Metadata := { ... }`
  placed **above** `#doc`.

- **Title & headings** → First `# Title` becomes `#doc (Manual) "Title" =>` with
  a `%%% tag := "<slug>" %%%` block; `##`–`######` shift up one level
  (`#`–`#####`).

- **Internal links** → `[Text](other-note.md)` becomes Verso cross-references
  `{ref "other-note"}[Text]`.

  - **Code fences** → Forces closing 5-backtick fences to column 0 so Verso's
    parser accepts them.

- **Comments** → Strips `<!-- ... -->` HTML comments outside code blocks (and
  remember not to put `--` Lean comments after `#doc ... =>`, since Verso parses
  everything after `=>` as prose).

### Step 3: Register and verify in Lean

1. Add `import Brain.Concepts.MyNote` above `#doc` and
   `{include 1 Brain.Concepts.MyNote}` inside the `#doc` body in `Brain.lean`.

1. Run `lake build` and `lake check` to verify the metadata, cross-references,
   and any embedded \`\`\`\`lean\` blocks compile cleanly.

(Alternative for heavy custom conversion: you can also write a small Pandoc Lua
filter to emit Verso syntax directly from Pandoc's AST, though the two-step
Pandoc → Markdown → `md_to_verso.py` pipeline is usually simpler to maintain.)

### Pandoc Markdown to Lean

Because Pandoc already has a battle-tested Markdown parser, the cleanest way to
parse Pandoc Markdown in Lean 4 is usually **to let Pandoc emit its typed JSON
AST (`pandoc -t json`) and parse that JSON in Lean using
`Lean.Data.Json`**—rather than re-implementing Markdown's edge cases in a
hand-rolled character parser.

Below is a complete, self-contained Lean 4 module that defines the Pandoc AST
types you need, parses `pandoc -t json` output via `Lean.Data.Json`, and
converts it straight into `Verso.Doc` (`Part`, `Block`, `Inline`) so it plugs
right into your existing `Brain.ExportMd` / Verso workflow.

### 1. Generate the Pandoc JSON AST

From any Markdown (or HTML, AsciiDoc, DOCX, etc.) file:

```bash
pandoc input.md -f markdown -t json -o input.ast.json

```

_(Or call `IO.Process.output` directly from Lean:)_

```lean
IO.Process.output {
  cmd := "pandoc"
  args := #["-f", "markdown", "-t", "json", path]
}
```

### 2. `Brain/ImportPandoc.lean`

```lean
import Lean.Data.Json
import Verso.Doc

open Lean (Json FromJson fromJson? toJson)
open Verso.Doc

namespace Brain.ImportPandoc

/-- Subset of Pandoc's JSON Inline AST. -/
inductive PInline where
  | str (s : String)
  | space
  | softBreak
  | lineBreak
  | emph (xs : Array PInline)
  | strong (xs : Array PInline)
  | code (s : String)
  | math (isDisplay : Bool) (s : String)
  | link (xs : Array PInline) (url : String)
  | image (alt : Array PInline) (url : String)
  | rawInline (fmt : String) (s : String)
  | unknown (tag : String)
  deriving Repr

/-- Subset of Pandoc's JSON Block AST. -/
inductive PBlock where
  | header (level : Nat) (id : String) (inlines : Array PInline)
  | para (inlines : Array PInline)
  | plain (inlines : Array PInline)
  | codeBlock (lang : String) (code : String)
  | bulletList (items : Array (Array PBlock))
  | orderedList (items : Array (Array PBlock))
  | blockQuote (blocks : Array PBlock)
  | rawBlock (fmt : String) (s : String)
  | unknown (tag : String)
  deriving Repr

private def getTag (j : Json) : Except String String := do
  let t ← j.getObjVal? "t"
  t.getStr?

private def getContents (j : Json) : Except String Json :=
  j.getObjVal? "c"

partial def parseInline (j : Json) : Except String PInline := do
  let tag ← getTag j
  match tag with
  | "Str" =>
      return .str (← (← getContents j).getStr?)
  | "Space" =>
      return .space
  | "SoftBreak" =>
      return .softBreak
  | "LineBreak" =>
      return .lineBreak
  | "Emph" =>
      let arr ← (← getContents j).getArr?
      return .emph (← arr.mapM parseInline)
  | "Strong" =>
      let arr ← (← getContents j).getArr?
      return .strong (← arr.mapM parseInline)
  | "Code" =>
      -- c = [attr, text]
      let arr ← (← getContents j).getArr?
      let txt ← arr[1]!.getStr?
      return .code txt
  | "Math" =>
      -- c = [{t: "InlineMath"|"DisplayMath"}, text]
      let arr ← (← getContents j).getArr?
      let mode ← getTag arr[0]!
      let txt ← arr[1]!.getStr?
      return .math (mode == "DisplayMath") txt
  | "Link" =>
      -- c = [attr, inlines, [url, title]]
      let arr ← (← getContents j).getArr?
      let inlines ← arr[1]!.getArr? >>= (·.mapM parseInline)
      let target ← arr[2]!.getArr?
      let url ← target[0]!.getStr?
      return .link inlines url
  | "Image" =>
      -- c = [attr, altInlines, [url, title]]
      let arr ← (← getContents j).getArr?
      let alt ← arr[1]!.getArr? >>= (·.mapM parseInline)
      let target ← arr[2]!.getArr?
      let url ← target[0]!.getStr?
      return .image alt url
  | "RawInline" =>
      let arr ← (← getContents j).getArr?
      return .rawInline (← arr[0]!.getStr?) (← arr[1]!.getStr?)
  | other =>
      return .unknown other

partial def parseBlock (j : Json) : Except String PBlock := do
  let tag ← getTag j
  match tag with
  | "Header" =>
      -- c = [level, [id, classes, kvs], inlines]
      let arr ← (← getContents j).getArr?
      let level ← arr[0]!.getNat?
      let attr ← arr[1]!.getArr?
      let id ← attr[0]!.getStr?
      let inlines ← arr[2]!.getArr? >>= (·.mapM parseInline)
      return .header level id inlines
  | "Para" =>
      let arr ← (← getContents j).getArr?
      return .para (← arr.mapM parseInline)
  | "Plain" =>
      let arr ← (← getContents j).getArr?
      return .plain (← arr.mapM parseInline)
  | "CodeBlock" =>
      -- c = [[id, classes, kvs], code]
      let arr ← (← getContents j).getArr?
      let attr ← arr[0]!.getArr?
      let classes ← attr[1]!.getArr?
      let lang ← if classes.isEmpty then pure "" else classes[0]!.getStr?
      let code ← arr[1]!.getStr?
      return .codeBlock lang code
  | "BulletList" =>
      let items ← (← getContents j).getArr?
      let parsed ← items.mapM fun item => do
        (← item.getArr?).mapM parseBlock
      return .bulletList parsed
  | "OrderedList" =>
      -- c = [listAttr, items]
      let arr ← (← getContents j).getArr?
      let items ← arr[1]!.getArr?
      let parsed ← items.mapM fun item => do
        (← item.getArr?).mapM parseBlock
      return .orderedList parsed
  | "BlockQuote" =>
      let arr ← (← getContents j).getArr?
      return .blockQuote (← arr.mapM parseBlock)
  | "RawBlock" =>
      let arr ← (← getContents j).getArr?
      return .rawBlock (← arr[0]!.getStr?) (← arr[1]!.getStr?)
  | other =>
      return .unknown other

/-- Parse a full Pandoc JSON document into an array of top-level blocks. -/
def parsePandocJson (raw : String) : Except String (Array PBlock) := do
  let json ← Json.parse raw
  let blocks ← json.getObjVal? "blocks"
  (← blocks.getArr?).mapM parseBlock

/-! ### Conversion to `Verso.Doc` -/

partial def PInline.toVerso {g : Genre} : PInline → Inline g
  | .str s             => .text s
  | .space             => .text " "
  | .softBreak         => .text " "
  | .lineBreak         => .linebreak "\n"
  | .emph xs           => .emph (xs.map toVerso)
  | .strong xs         => .bold (xs.map toVerso)
  | .code s            => .code s
  | .math true s       => .math .display s
  | .math false s      => .math .inline s
  | .link xs url       => .link (xs.map toVerso) url
  | .image alt url     =>
      let altText := alt.foldl (fun acc x =>
        match x with
        | .str s => acc ++ s
        | .space => acc ++ " "
        | _      => acc) ""
      .image altText url
  | .rawInline _ s     => .text s
  | .unknown _         => .text ""

partial def PBlock.toVerso {g : Genre} : PBlock → Block g
  | .para xs           => .para (xs.map PInline.toVerso)
  | .plain xs          => .para (xs.map PInline.toVerso)
  | .codeBlock _ code  => .code code
  | .bulletList items  =>
      .ul (items.map fun bs => { contents := bs.map PBlock.toVerso })
  | .orderedList items =>
      .ol 1 (items.map fun bs => { contents := bs.map PBlock.toVerso })
  | .blockQuote bs     => .blockquote (bs.map PBlock.toVerso)
  | .header _ _ xs     => .para #[.bold (xs.map PInline.toVerso)]
  | .rawBlock _ s      => .code s
  | .unknown _         => .concat #[]

end Brain.ImportPandoc

```

### 3. Quick Usage Example

You can run Pandoc directly from a Lean `IO` executable or test it on a
pre-generated `.ast.json` file:

```lean
import Brain.ImportPandoc

open Brain.ImportPandoc

def loadPandocMarkdown (path : System.FilePath) : IO (Array PBlock) := do
  let out ← IO.Process.output {
    cmd := "pandoc"
    args := #["-f", "markdown", "-t", "json", path.toString]
  }
  if out.exitCode != 0 then
    throw <| IO.userError s!"pandoc failed: {out.stderr}"
  match parsePandocJson out.stdout with
  | .ok blocks => return blocks
  | .error err => throw <| IO.userError s!"AST parse error: {err}"

```

### Notes for Your Verso Pipeline

- **Safe array indexing:** In `parseInline` and `parseBlock`, `arr[1]!` assumes
  valid Pandoc JSON output (which always matches those arities); if you want
  total safety against malformed JSON, swap `arr[i]!` for `arr[i]?` with
  `.toExcept`.
- **Round-tripping:** Every `PInline` / `PBlock` constructor above mirrors the
  `Inline g` and `Block g` constructors already handled in your
  `Brain/ExportMd.lean` (`inlineToMd`, `blockToMd`).
- **Nested sections:** If you want `.header level id inlines` to build nested
  `Verso.Doc.Part g` trees instead of flattening to bold paragraphs, walk the
  `Array PBlock` with a stack keyed by `level`.

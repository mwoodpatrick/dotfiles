import VersoManual
import Brain
import Brain.ExportMd

open Verso.Doc
open Verso.Genre Manual
open Verso.Genre.Manual
open Brain.AIXF

def slugify (s : String) : String :=
  s.toLower.toList
    |>.map (fun c => if c.isAlphanum then c else '-')
    |> String.ofList

def partBodyToMd {g : Genre} (p : Part g) : String :=
  let body := p.content.map blockToMd |>.toList |> String.join
  let subs := p.subParts.map (partToMd 2) |>.toList |> String.join
  s!"{body}{subs}"

def writeNote (outDir : String) (m : Metadata) (p : Part Manual) : IO Unit := do
  let title := p.title.map inlineToMd |>.toList |> String.join
  let frontmatter ← m.toYaml title
  let body := partBodyToMd p
  let fileName := s!"{slugify title}.md"
  IO.FS.writeFile s!"{outDir}/{fileName}" (frontmatter ++ body)
  IO.println s!"Wrote {outDir}/{fileName}"

def main : IO Unit := do
  let root := %doc Brain
  let outDir := "out/md"
  IO.FS.createDirAll outDir

  -- Write root index.md with metaRoot frontmatter
  let rootTitle := root.title.map inlineToMd |>.toList |> String.join
  let rootFm ← metaRoot.toYaml rootTitle
  IO.FS.writeFile s!"{outDir}/index.md" (rootFm ++ partBodyToMd root)
  IO.println s!"Wrote {outDir}/index.md"

  -- Write each included note
  for sub in root.subParts do
    let title := sub.title.map inlineToMd |>.toList |> String.join
    if title == "Trust Expiry in Agentic Knowledge Graphs" then
      writeNote outDir metaTrustExpiry sub
    else
      let fileName := s!"{slugify title}.md"
      IO.FS.writeFile s!"{outDir}/{fileName}" (partToMd 1 sub)
      IO.println s!"Wrote {outDir}/{fileName} (no frontmatter)"

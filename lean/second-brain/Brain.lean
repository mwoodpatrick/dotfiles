import VersoManual
import Brain.AIXF

-- Import atomic note modules (each registers its own #doc chapter/section)
import Brain.Concepts.TrustExpiry
-- import Brain.Proofs.ExampleProof
-- import Brain.Specs.ProjectConstitution
-- import Brain.Journal.Log2026_12

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Brain.AIXF

def metaRoot : Brain.AIXF.Metadata := {
  type       := DocType.spec
  status     := DocStatus.stable
  id         := "urn:ai-xf:spec:second-brain-root"
  aliases    := ["root", "table-of-contents"]
  created    := zoned("2026-12-27T00:04:31[America/Los_Angeles]")
  updated    := zoned("2026-12-27T00:04:31[America/Los_Angeles]")
  reviewedBy := Actor.human "mwoodpatrick"
}

-- Uncomment as you add modules:
-- # Proofs
-- {include 2 Brain.Proofs.ExampleProof}
--
-- # Specs
-- {include 2 Brain.Specs.ProjectConstitution}
--
-- # Journal
-- {include 2 Brain.Journal.Log2026_12}

#doc (Manual) "Second Brain" =>
%%%
tag := "index"
%%%

A compiler-checked, Git-tracked Lean 4 + Verso knowledge base combining
long-form narrative notes with verified code, specs, and cross-references.

{include 1 Brain.Concepts.TrustExpiry}

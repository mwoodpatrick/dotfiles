-- MetaData for my Lean wiki
import Std.Time
open Std.Time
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

  -- ∀ ℕ ℂ ℚ ∃ 

structure Metadata where
  type       : DocType
  status     : DocStatus
  id         : String
  aliases    : List String := []
  links      : List TypedLink := []
  created    : IO DateTime
  updated    : IO DateTime
  reviewedBy : Actor
  expiresAt  : Option (IO DateTime) := none
  sources    : List String := []

-- Allow times to use named time zone's 
-- Lean looks up the tz database at runtime
instance : Repr Metadata where
  reprPrec m _ :=
    let expiresRepr := match m.expiresAt with
      | none   => "none"
      | some _ => "some <IO DateTime>"
    "{"
      ++ " type := " ++ repr m.type
      ++ ", status := " ++ repr m.status
      ++ ", id := " ++ repr m.id
      ++ ", aliases := " ++ repr m.aliases
      ++ ", links := " ++ repr m.links
      ++ ", created := <IO DateTime>"
      ++ ", updated := <IO DateTime>"
      ++ ", reviewedBy := " ++ repr m.reviewedBy
      ++ ", expiresAt := " ++ expiresRepr
      ++ ", sources := " ++ repr m.sources
      ++ " }"

-- Allow #eval to print the actual resolved timestamps
def Metadata.show (m : Metadata) : IO String := do
  let created ← m.created
  let updated ← m.updated
  let expiresStr ← match m.expiresAt with
    | none     => pure "none"
    | some act => pure s!"some ({toString (← act)})"
  return s!"\{ type := {repr m.type}"
    ++ s!", status := {repr m.status}"
    ++ s!", id := {repr m.id}"
    ++ s!", aliases := {repr m.aliases}"
    ++ s!", links := {repr m.links}"
    ++ s!", created := {toString created}"
    ++ s!", updated := {toString updated}"
    ++ s!", reviewedBy := {repr m.reviewedBy}"
    ++ s!", expiresAt := {expiresStr}"
    ++ s!", sources := {repr m.sources} }"

def DocType.toYaml : DocType → String
  | .concept  => "concept"
  | .spec     => "spec"
  | .proof    => "proof"
  | .playbook => "playbook"
  | .journal  => "journal"

def DocStatus.toYaml : DocStatus → String
  | .draft      => "draft"
  | .stable     => "stable"
  | .deprecated => "deprecated"

def LinkRel.toYaml : LinkRel → String
  | .dependsOn   => "depends_on"
  | .replaces    => "replaces"
  | .contradicts => "contradicts"
  | .cites       => "cites"

def Actor.toYaml : Actor → String
  | .human name   => s!"human:{name}"
  | .process name => s!"process:{name}"

def Metadata.toYaml (m : Metadata) (title : String) : IO String := do
  let created ← m.created
  let updated ← m.updated
  let expiresLine ← match m.expiresAt with
    | none     => pure ""
    | some act => pure s!"\n  expires_at: \"{toString (← act)}\""
  let aliasesBlock :=
    if m.aliases.isEmpty then ""
    else "\naliases:\n" ++ (m.aliases.map (s!"  - {·}") |> String.intercalate "\n")
  let linksBlock :=
    if m.links.isEmpty then ""
    else "\nlinks:\n" ++ (m.links.map (fun l =>
      s!"  - rel: {l.rel.toYaml}\n    target: \"{l.target}\"") |> String.intercalate "\n")
  let sourcesBlock :=
    if m.sources.isEmpty then ""
    else "\n  sources:\n" ++ (m.sources.map (s!"    - \"{·}\"") |> String.intercalate "\n")
  return s!"---\ntype: {m.type.toYaml}\nstatus: {m.status.toYaml}\nid: \"{m.id}\"\ntitle: \"{title}\"{aliasesBlock}{linksBlock}\nprovenance:\n  created: \"{toString created}\"\n  updated: \"{toString updated}\"\n  reviewed_by: \"{m.reviewedBy.toYaml}\"{expiresLine}{sourcesBlock}\n---\n\n"

end Brain.AIXF

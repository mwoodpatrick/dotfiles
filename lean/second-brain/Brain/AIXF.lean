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

end Brain.AIXF

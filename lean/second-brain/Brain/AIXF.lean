-- Brain/AIXF.lean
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

structure Metadata where
  type       : DocType
  status     : DocStatus
  id         : String
  aliases    : List String := []
  links      : List TypedLink := []
  created    : String
  updated    : String
  reviewedBy : Actor
  expiresAt  : Option String := none
  sources    : List String := []
  deriving Repr

end Brain.AIXF

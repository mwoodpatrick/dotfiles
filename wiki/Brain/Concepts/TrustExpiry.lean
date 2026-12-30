import VersoManual
import Brain.AIXF

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Brain.AIXF

-- Keep your typed AI-XF metadata in a checked Lean definition until you
-- define a custom Verso genre whose PartMetadata extends Manual.PartMetadata
def metaTrustExpiry : Brain.AIXF.Metadata := {
  type := DocType.concept
  status := DocStatus.stable
  id := "urn:ai-xf:concept:trust-expiry-001"
  aliases := ["review-decay", "stale-attestation"]
  links := [
    { rel := LinkRel.dependsOn, target := "urn:ai-xf:concept:okf-bundle-spec" },
    { rel := LinkRel.replaces,  target := "urn:ai-xf:concept:static-verification-note" }
  ]
  created := zoned("2026-12-27T00:04:31[America/Los_Angeles]")
  updated := zoned("2026-12-27T00:04:31[America/Los_Angeles]")
  reviewedBy := Actor.human "mwoodpatrick"
  expiresAt := some (zoned("2027-06-20T00:00:00[America/Los_Angeles]"))
  sources := ["https://okf.md/tools/"]
}

#doc (Manual) "Trust Expiry in Agentic Knowledge Graphs" =>
%%%
tag := "trust-expiry"
%%%

A review stops counting once its underlying artifact or validity window expires.
Rather than treating verification as a permanent boolean, AI-XF tracks explicit
expiration timestamps alongside actor provenance.

# Formal Invariant

```lean
structure Attestation where
  actor : String
  issuedAt : Nat
  ttlSeconds : Nat
  deriving Repr

def isTrusted (a : Attestation) (now : Nat) : Bool :=
  now ≤ a.issuedAt + a.ttlSeconds

theorem expired_not_trusted (a : Attestation) (now : Nat)
    (h : now > a.issuedAt + a.ttlSeconds) :
    isTrusted a now = false := by
  simp [isTrusted, Nat.not_le.mpr h]
```

---
type: Concept
description: ""
---

type: concept
status: stable
id: "urn:ai-xf:concept:trust-expiry-001"
title: "Trust Expiry in Agentic Knowledge Graphs"
aliases:
  - review-decay
  - stale-attestation
links:
  - rel: depends_on
    target: "urn:ai-xf:concept:okf-bundle-spec"
    href: "../specs/okf-bundle-spec.md"
  - rel: replaces
    target: "urn:ai-xf:concept:static-verification-note"
    href: "../archive/static-verification-note.md"
provenance:
  created: "2026-11-12T09:00:00Z"
  updated: "2026-12-20T14:30:00Z"
  reviewed_by: "human:mwoodpatrick"
  expires_at: "2027-06-20T00:00:00Z"
  sources:
    - "https://okf.md/tools/"
---

A review stops counting once its underlying artifact or validity window expires.
Rather than treating verification as a permanent boolean, AI-XF tracks explicit
expiration timestamps alongside actor provenance.

## Formal Invariant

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

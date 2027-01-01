---
type: spec
title: Okf
description: My notes on the OKF format
resource: https://github.com/open-knowledge-format/open-knowledge-format
tags: []
status: stable
generated: { by: human:mwoodpatrick, at: 2027-01-01T15:57:48Z }
---

# OKF

**OKF** (Open Knowledge Format) and **AI-XF** (AI eXchange Format) are companion
specifications that build on Andrej Karpathy’s
[LLM-wiki pattern](https://cloud.google.com/blog/products/data-analytics/how-the-open-knowledge-format-can-improve-data-sharing)
to package human- and AI-readable knowledge as plain-text Markdown files with
structured YAML frontmatter and referenced in [AGENTS.md](AGENTS.md)

______________________________________________________________________

## 1. What OKF and AI-XF Are

### [OKF (Open Knowledge Format)](https://github.com/open-knowledge-format/open-knowledge-format)

Originally published by Google Cloud in 2026 and maintained as an open
specification, **OKF** defines a minimal convention for turning a directory of
Markdown files into a traversable knowledge graph for AI agents without
requiring a proprietary database, runtime, or SDK.

- **Structure ("Bundles"):** An OKF bundle is a folder of `.md` files (one
  concept per file) anchored by a root `index.md` manifest.
- **Minimal Conformance:** Every concept file contains YAML frontmatter with at
  least a non-empty `type` field (e.g., `concept`, `playbook`, `api`), optional
  lifecycle/trust fields (`status: draft | stable | deprecated`), and standard
  Markdown body links (`[label](other-file.md)`) that form edges in the graph.
- **Design Goal:** Separate knowledge producers (humans, export pipelines, LLMs)
  from consumers (agents, visualizers, search tools) using Git-friendly plain
  text.

#### AI-XF (AI eXchange Format)

**AI-XF** is a **strict superset** of OKF (with AI-XF v0.6 targeting OKF v0.3)
designed to test and supply stronger semantics needed by autonomous reasoning
agents and multi-source pipelines. Every valid AI-XF bundle is simultaneously a
valid OKF bundle. On top of OKF's baseline, AI-XF adds frontmatter keys and
rules for:

- **Stable Identity (`id`, `aliases`):** Permanent concept IDs so references
  survive file renames or directory moves.
- **Typed Relationships (`links` with `rel`):** Semantic edges (e.g.,
  distinguishing whether document B *replaces*, *depends on*, or *contradicts*
  document A), mirrored by plain Markdown links in the body for backward
  compatibility with OKF-only parsers.
- **Provenance & Trust:** Source attribution, per-claim provenance, actor
  conventions (`human:`, `process:`), and redacted/withheld link markers for
  access-controlled exports.
- **Freshness & Change Semantics:** Tombstones for deleted concepts, canonical
  serialization with content hashes, and deterministic cross-bundle name
  resolution (federation).

______________________________________________________________________

### 2. How OKF/AI-XF Compares to Wikitext Metadata

While both OKF/AI-XF and MediaWiki **wikitext** represent hyperlinked,
concept-oriented knowledge bases, they encode and manage metadata in
fundamentally different ways:

| Dimension | OKF / AI-XF | Wikitext (MediaWiki) |
| --- | --- | --- |
| **Where Metadata Lives** | **Explicitly separated at the top of the file** in a structured **YAML frontmatter** block (`--- ... ---`), cleanly isolated from the prose body. | **Embedded inline inside the markup body** via templates (e.g., `{{Infobox ...}}`), category tags (`[[Category:...]]`), magic words (`__NOTOC__`), parser functions, or external SQL/Wikibase tables. |
| **Schema & Typing** | **Strict, machine-parseable YAML types** (strings, lists, maps, ISO datetimes) governed by a formal spec (`type`, `id`, `status`, `links`). | **Convention-driven and loosely typed.** Template parameters (`|key = value`) are arbitrary text strings interpreted by Lua modules or template transclusions rather than a universal header schema. |
| **Relationships & Links** | **Dual-layer:** OKF uses standard Markdown links (`[text](path.md)`); AI-XF adds explicit **typed graph edges** (`rel`) in frontmatter (`links:`) so agents know *how* concepts relate. | **Untyped navigational wikilinks** (`[[Page Name]]`), template-implied links, and flat/hierarchical **Categories** (`[[Category:Topic]]`). Semantic typing requires extensions like Semantic MediaWiki or external Wikidata items. |
| **Identity & Renames** | **File path** in base OKF; **immutable `id` + `aliases`** in AI-XF frontmatter so links do not break when files move. | **Page title + namespace** (`Template:`, `Category:`, `Main`), backed by an internal database `page_id` and `#REDIRECT [[New Title]]` pages stored in SQL dumps. |
| **Lifecycle, Provenance & History** | **Self-contained in the file & Git:** Provenance, timestamps, deprecation status, and tombstones travel with the `.md` file itself (or in Git commit history). | **Externalized to the database:** Revision history, edit summaries, authors, and timestamps are stored outside the wikitext source in MediaWiki's SQL revision tables (or `<revision>` wrappers in XML dumps). |
| **Primary Consumer** | **AI agents, LLMs, and Git-based developer workflows** that need deterministic parsing without running a web server or database. | **Human editors and the MediaWiki PHP/Lua rendering engine**, which compiles templates and categories into HTML pages for browsers. |

### Key Takeaway

In **wikitext**, metadata is primarily **presentational and editorial**—woven
into the page via templates and categories to drive infoboxes, navigation, and
wiki indexing, while revision and provenance metadata live outside the text in a
SQL database. In **OKF/AI-XF**, metadata is
**portable and agent-first**—serialized as typed YAML frontmatter directly
inside standalone Markdown files so any LLM or script can traverse
relationships, verify provenance, and track concept lifecycles straight from the
filesystem.

## OKF References

Here are the primary references for **OKF (Open Knowledge Format)** and its
**AI-XF** superset:

- **OKF Home & Tooling Directory:** [okf.md](https://okf.md/) — overview of the
  spec, latest updates (v0.3), browser validator, OKF Viewer, and OKForest
  CLI/MCP server.
- **OKF Specification (Annotated Guide, v0.3):**
  [okf.md/spec/](https://okf.md/spec/) — developer walkthrough covering the v0.3
  spec, bundle structure, and minimal conformance rules (`type` field and
  `index.md`).
- **Original Google Cloud OKF Repo (v0.2):**
  [github.com/GoogleCloudPlatform/open-knowledge-format](https://github.com/GoogleCloudPlatform/open-knowledge-format/blob/main/SPEC.md)
  — archived v0.2 `SPEC.md` introducing provenance, trust, freshness, lifecycle,
  and attestation (development moved to the
  `open-knowledge-format/open-knowledge-format` project for v0.3).
- **Google Cloud Launch Announcement (June 12, 2026):**
  [How the Open Knowledge Format can improve data sharing](https://cloud.google.com/blog/products/data-analytics/how-the-open-knowledge-format-can-improve-data-sharing)
  — background on OKF's design goals, producer/consumer independence, and
  initial v0.1 release.
- **GitBook Explainer (June 18, 2026):**
  [What is OKF? Understanding Google's Open Knowledge Format](https://www.gitbook.com/blog/what-is-okf-open-knowledge-format)
  — comparison of OKF against RAG and metadata catalogs.
- **AI-XF Format Repository (v0.6):**
  [github.com/DavidROliverBA/ai-xf-format](https://github.com/DavidROliverBA/ai-xf-format)
  — strict superset of OKF v0.3 adding stable identity, typed relationships,
  provenance, federation, tombstones, canonical serialization/content hashes,
  and change semantics.

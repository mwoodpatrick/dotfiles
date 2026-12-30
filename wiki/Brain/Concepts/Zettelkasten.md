---
type: BigQuery Table
title: Zettelkasten
description: Describe the one doc per concept organization
resource: https://gemini.google.com/app/e19ff0b3832ddbf9#aec3644d4acfe22f
tags: []
status: stable
generated: { by: human:mwoodpatrick, at: 2026-12-30T15:54:48Z }
---

## Zettelkasten

**Zettelkasten** (German for "slip box" or "card index") is a personal knowledge
management (PKM) and note-taking methodology designed to foster networked
thought, long-term memory retention, and idea generation. Popularized by German
sociologist Niklas Luhmann—who used a physical index card system to publish
dozens of books and hundreds of academic articles—it replaces rigid,
hierarchical folders with a dynamic web of interconnected notes.

### Core Principles

- **Atomicity:** Each note ("Zettel") contains one single, self-contained idea
  written in your own words, making it easy to link, recombine, and reference
  across different contexts.
- **Networked Linking:** Notes connect via explicit bidirectional links (forward
  links and backlinks), deriving value from the relationships between ideas
  rather than sheer volume.
- **Bottom-Up Emergence:** Instead of pre-defining a top-down directory
  structure, topics, clusters, and insights emerge naturally as connections
  multiply over time.
- **Decentralization:** No note is confined to a single static "home"; a note
  can bridge disparate domains and interdisciplinary insights.

#### The Four Types of Notes

1. **Fleeting Notes:** Quick, temporary thoughts or reminders captured on the
   fly, regularly processed and either discarded or expanded into permanent
   notes.
1. **Literature Notes:** Summaries and quotes from consumed content (books,
   papers, articles, podcasts) accompanied by bibliographic metadata and
   citations.
1. **Permanent Notes (Core Zettels):** The backbone of the
   system—self-contained, fully formulated thoughts written in complete
   sentences and explicitly linked to existing permanent notes.
1. **Structure Notes / Maps of Content (MOCs):** High-level index notes that
   organize and curate links to related permanent notes on a broad topic or
   project.

#### Modern Digital Tools

Digital Zettelkasten workflows typically use plain Markdown files and native
bidirectional linking:

- **Obsidian:** Local-first Markdown tool with interactive graph views,
  `[[wiki-links]]`, and backlink panels.

- **Logseq:** Open-source, outliner-centric knowledge base with bidirectional
  linking and block-level referencing.

- **Zettlr:** Open-source Markdown editor architected around academic research
  and the Zettelkasten method.

- **Neovim:** Paired with plugins like `obsidian.nvim` or `zk-nvim` to manage
  Markdown-based vaults inside the terminal.

### Workflows

Using **Hermes Agent** (Nous Research) as the orchestrator for
**Zettelkasten-to-SDD** unites emergent personal knowledge management with
deterministic code synthesis.

Hermes is particularly suited for this because it features
**persistent layered memory** (SQLite + FTS5), a
**self-improving skill engine (`SKILL.md`)**, multi-platform gateways, and
native support for open-weights models (such as `qwen3.5:cloud` or local
backends).

______________________________________________________________________

#### The Three-Layer Architecture

```text
┌─────────────────────────────────────────────────────────────┐
│ 1. KNOWLEDGE LAYER (Zettelkasten / Obsidian Vault)         │
│    • Literature & Fleeting Notes (Research, exploration)    │
│    • Permanent Notes & MOCs (Atomic architectural ideas)    │
└──────────────────────────────┬──────────────────────────────┘
                               │  Hermes /distill /specialize
                               ▼
┌─────────────────────────────────────────────────────────────┐
│ 2. SPECIFICATION LAYER (SDD / Machine Contracts)           │
│    • .specify/constitution.md (Invariants & constraints)    │
│    • .specify/domain-model.yml & api-contracts.json        │
│    • .hermes/skills/ (Procedural workflow rules)           │
└──────────────────────────────┬──────────────────────────────┘
                               │  Hermes Autonomous Tool Loops
                               ▼
┌─────────────────────────────────────────────────────────────┐
│ 3. EXECUTION & VERIFICATION LAYER (Code & Evals)            │
│    • Codebase / Implementation Files                        │
│    • Test Suites (Plenary, Pytest, Schema Validators)       │
│    • Closed-Loop Self-Correction & Skill Crystallization    │
└─────────────────────────────────────────────────────────────┘

```

______________________________________________________________________

##### Step-by-Step Implementation Workflow

###### 1. Context Scoping: Vault Integration

Hermes can be directed to your local Zettelkasten/Obsidian vault to act as its
external semantic memory:

- **Scoped Execution:** Point Hermes to the vault root via `--in` or isolate its
  memory with a profile:

```bash
export HERMES_HOME="$HOME/.hermes/state"
hermes --in "$HOME/Vaults/KnowledgeBase" -m "ollama-cloud/qwen3.5:cloud"

```

- **Vault Reading:** Hermes reads atomic notes, follows `[[wikilinks]]`, and
  resolves Maps of Content (MOCs) to extract design decisions and domain context
  without hallucinating requirements.

###### 2. Spec Distillation: Turning Zettels into `.specify/` Contracts

Instruct Hermes to synthesize unstructured, bottom-up atomic notes into an
immutable SDD contract inside your project repository:

```bash
hermes run "Read notes tagged #architecture/session-manager from my vault and distill them into .specify/domain-model.yml and .specify/constitution.md."

```

This transforms conceptual brainstorms into concrete schemas (entities,
attributes, state invariants, and public APIs).

###### 3. Agent Guardrails via `SKILL.md`

Hermes uses procedural skill definitions (`SKILL.md`) to govern how it
implements specifications. Create a custom skill at
`.hermes/skills/sdd-executor/SKILL.md` (or project-level):

```markdown
---
name: sdd-executor
description: Execute code implementation strictly bounded by .specify/ contracts and verification evals.
requirements:
  - git
---

# Spec-Driven Execution Protocol

When implementing tasks:
1. Always parse `.specify/constitution.md` and `.specify/domain-model.yml` before modifying files.
2. Generate or run corresponding test suites (evals) immediately after making changes.
3. If tests fail, inspect the stack trace and self-correct against the spec invariant.
4. Never introduce dependencies or API methods not documented in `.specify/`.

```

###### 4. Autonomous Execution & Verification Loop

Trigger Hermes to implement features against the contracts:

```bash
hermes run "Implement the domain models outlined in .specify/domain-model.yml and verify all tests pass."

```

- **Eval-Gated Feedback:** If an eval fails (e.g., a unit test or schema check),
  Hermes captures the error trace and iteratively refines its code until it
  passes.

- **Skill Crystallization:** When Hermes successfully executes a complex
  multi-step build or refactoring trajectory, its learning engine automatically
  distills the solution into a new procedural skill, preventing repeated
  mistakes in future sessions.

______________________________________________________________________

##### Daily Operational Commands

| Objective | Command |
|------------------------------|------------------------------------------------------------------------------------------------------|
| **Ingest & Brainstorm** | `hermes --in ~/Vault -m "ollata-cloud/qwen3.5:cloud" chat` |
| **Synthesize Spec** | `hermes run "Generate .specify/api-contracts.json from note [[Neovim-RPC-Model]]"` |
| **Execute SDD Pipeline** | `hermes run "Run SDD build for module session_manager and report test evals"` |
| **Curate / Memory Sync** | `hermes curator run` *(or let Hermes background tasks prune stale memory)* |

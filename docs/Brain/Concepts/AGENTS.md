---
type: Concept
description: ""
---

# AGENTS.md

**AGENTS.md** is an open, Markdown-based file format designed as a "README for
AI coding agents". It lives at the root of a repository (and optionally inside
nested subdirectories for monorepos) to give coding agents a predictable place
to find project-specific context, build/test commands, coding conventions, and
guardrails—without cluttering the human-facing `README.md`.

Because it is intentionally kept as plain Markdown with
**no required fields or strict schema**, you can structure it with whatever
headings suit your project. It is stewarded by the
**Agentic AI Foundation under the Linux Foundation** and supported across a wide
range of coding agents and tools (such as Gemini CLI, Codex, OpenCode, Cursor,
Windsurf, and others).

## Where It Is Defined & Documented

* **Official website & guide:** [agents.md](https://agents.md/) — Explains the
  format's goals, provides minimal examples, and lists compatible agents and FAQ
  details.
* **Official GitHub repository:**
  [github.com/agentsmd/agents.md](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Fagentsmd%2Fagents.md)
  — Houses the open format overview, examples, and the source for the
  `agents.md` website.
* **Tool-specific documentation:** Because individual harnesses handle
  discovery, precedence, and compatible filenames slightly differently, each
  agent's own docs cover how it loads `AGENTS.md` (for example, nested directory
  resolution and fallback filenames).

### Common Conventions in Practice

* **Placement & nesting:** Place a primary `AGENTS.md` at the repo root; in
  large monorepos, add nested `AGENTS.md` files inside subprojects so agents
  apply the closest file in the directory tree.
* **Typical contents:** Project overview, exact build/test/lint commands,
  repository boundaries (e.g., which directories are generated and shouldn't be
  hand-edited), style rules, and safety/approval constraints.
* **Case sensitivity:** Use uppercase `AGENTS.md` for consistency across
  operating systems and tools.

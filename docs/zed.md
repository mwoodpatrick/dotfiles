---
type: Concept
title: Zed
description: "Using Zed on my NixOS Desktop"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:37:07Z }
---

**Zed** is a modern, GUI-first code editor created by the original authors of Atom and Tree-sitter. Built in native Rust with GPU-accelerated rendering, it is designed around a "zero-config modern features" workflow rather than heavy manual plugin assembly.

### Key Characteristics

- **Built-in tooling:** Language Server Protocol (LSP) support, Tree-sitter syntax highlighting, fuzzy finding, Git integration, AI assistance, and real-time collaboration are integrated into the core application.

- **Configuration & editing:** Configured primarily through JSON settings files, with a built-in Vim mode (`"vim_mode": true`) for modal editing.

- **AI & agent workflows:** Supports inline prompts, MCP (Model Context Protocol), and ACP (Agent Client Protocol) to connect with external agents such as Claude Code or OpenCode.

- **Collaboration & performance:** Offers native multiplayer features (shared projects, voice chat, and live cursors) and runs lightly for a GUI editor (~140 MB idle), though remote/SSH editing is still improving compared to terminal-native tools and its extension marketplace (~800+ plugins) is narrower than larger ecosystems.
  Comparing **Zed** and **Neovim** is a trade-off between a **GPU-accelerated, batteries-included GUI editor** and a **terminal-native, infinitely composable modal editor** —and in late 2026, that comparison increasingly hinges on how both act as hosts for **ACP (Agent Client Protocol)** and **MCP (Model Context Protocol)** workflows.

### Editor Comparison: Zed vs. Neovim

| Dimension | Zed | Neovim |
| --- | --- | --- |
| **Runtime & UI** | Native Rust GUI with GPU-accelerated rendering; zero-config defaults via JSON.

| Terminal-native async core (or GUI wrappers like Neovide); Lua-driven assembly (`init.lua` / `vim.pack`).

|
| **Modal Editing** | Built-in Vim mode (`"vim_mode": true`); fast and polished for standard motions.

| The reference standard; full fidelity, registers, macros, and custom operators.

|
| **Remote & SSH** | Improving, but centered on a local GUI wrapper.

| Native over SSH, containers, and `tmux` with minimal overhead.

|
| **Multiplayer** | Native real-time collaboration (cursors, voice, shared context).

| Plugin-dependent and generally less cohesive.

|
| **Extensions & Ecosystem** | Curated extension marketplace and ACP registry; narrower scripting surface than Lua.

| Massive plugin ecosystem (`blink.cmp`, `telescope.nvim`, `oil.nvim`, `codecompanion.nvim`).

|
| **Memory Footprint** | Light for a GUI (~140 MB idle).

| Very light (~30–50 MB idle, excluding heavy LSP/agent processes).

|

______________________________________________________________________

### Zed AI vs. `codecompanion.nvim`

Both support **ACP** (running external agents like Claude Code, Codex, or OpenCode) and **MCP** (connecting external tools/resources), but they differ sharply in ownership, ergonomics, and upgrade friction.

| Aspect | Zed AI (Native Layer) | `codecompanion.nvim` (Neovim Plugin) |
| --- | --- | --- |
| **Architecture** | Built into the editor across three agent paths: **Zed Agent**, **External Agents (ACP)**, and **Terminal Threads** (plus Zeta edit predictions). | Plugin-orchestrated workflows inside Neovim buffers: chat buffers, inline edits, code reviews, adapters, and ACP agents. |
| **MCP Handling** | Native MCP support on Zed Agent; configured MCP servers may be forwarded over ACP depending on the external agent. | Runs MCP servers for chat tools/prompts; ACP agents generally use their own/forwarded setup rather than CodeCompanion's MCP client. |
| **Diff & Review UX** | Unified diffs, Agent Panel, Threads Sidebar, optional per-thread worktrees, and multiplayer/Delta workflows. | Native Neovim Markdown chat buffers, inline diff accept/reject flows, and `code_review` comments.

|
| **Config & Auth** | Split rulebooks: Zed owns hosted/BYOK auth for Zed Agent, while ACP/CLI agents own their own auth and often ignore Zed profiles/skills. | Free/Apache-2.0 Lua config with full BYOK/Ollama control and project rules (`CLAUDE.md`, skills, prompt libraries). |
| **Maintenance & Churn** | Actively shipped by Zed with ACP defaults, session notices/compaction, and sandbox caveats (sandbox protects native agent, not ACP/terminal paths). | Fast-moving Apache-2.0 project (v20.x in late 2026, requiring Neovim 0.12+); expects version pinning and migration attention. |

______________________________________________________________________

### Which Fits What Workflow

- **Pick Zed + Zed AI** if you want one fast GUI for parallel agent threads, worktrees, ACP harnesses, and multiplayer review without maintaining Neovim UI/plugin glue.

- **Pick Neovim + `codecompanion.nvim`** if you live in terminal/SSH/NixOS workflows, want buffers-as-first-class-citizens, and prefer explicit Lua/adapter control—at the cost of pinning versions and debugging config drift.

- **Split the difference:** Keep Neovim for SSH, quick edits, and your `blink.cmp` / `minuet-ai.nvim` / `codecompanion.nvim` setup, and use Zed when you want its GUI diff/thread ergonomics or ACP host on local repos.

**Yes, Zed is open source.** Its source code is published in the `zed-industries/zed` repository and is developed by Zed Industries, Inc.

### Licensing & Boundaries

- **Core editor & collaboration server:** Primarily licensed under **GPL-3.0-or-later**.
- **Reusable components:** Portions intended for reuse—most notably the **GPUI** UI framework—are licensed under **Apache-2.0**.
- **Trademarks & contributions:** Open-source licenses cover the code, not Zed Industries' trademarks/branding, and contributions are subject to their contributor agreement.
- **Hosted services vs. editor:** The editor itself is open source and usable with your own API keys or external agents, while paid tiers (such as Pro and Business) monetize Zed-hosted AI inference, team/admin features, and cloud services governed by Zed's Terms of Service.

**Zed AI** isn’t a separate app—it is the built-in AI layer inside the **Zed** code editor, and **yes, it is actively maintained and enhanced**.

### What Zed AI Includes

Zed structures its AI features around native editor speed, multiplayer context, and open protocols rather than locking you into a single harness:

- **Three Agent Paths (in the Agent Panel & Threads Sidebar)**

- **Zed Agent:** Native agentic editing using Zed-configured LLM providers, tools, skills, instructions, and MCP servers.

- **External Agents (ACP):** Connects external agents (such as Claude, Codex, OpenCode, Copilot, or Cursor) over the Agent Client Protocol with their own auth/config.

- **Terminal Threads:** Organizes CLI/TUI agents alongside your sidebar and supports running parallel threads.

- **Edit Predictions (Zeta):** Keystroke-level next-edit predictions designed for low-latency inline flow.

- **Inline Assists & Diff Review:** Streams targeted edits and lets you review changes in unified diffs.

- **Model & Provider Flexibility:** Supports hosted models through Zed, bring-your-own-key APIs, and local models via Ollama.

### Maintenance & Recent Enhancements

Release notes and roadmap tracking show active engineering across both agent ergonomics and core editor performance:

- **ACP & Remote Workflows:** Added Markdown plans and subagent displays for ACP agents, plus support for global skills (`~/.agents/skills`) across SSH, WSL, and dev container projects.
- **Agent Controls & Providers:** Added thread-only overrides for models, profiles, and thinking effort; thread import commands; configurable terminal output limits; thinking-level controls for Ollama; and updates to cloud provider catalogs.
- **Streaming & Memory Fixes:** Reduced CPU/memory overhead during agent waits, long threads, image attachments, and inline streaming edits.
- **Roadmap Items:** Ongoing or planned work includes smoother ACP interactions, Plan Mode for the Zed Agent, async collaboration, code history as context, and Zed on the Web.

For your existing setup notes, the ACP/Ollama/SSH improvements are the most relevant—especially if you want to keep using tools like OpenCode or local Ollama models while letting Zed handle the UI.

Here is a direct comparison between **Zed** and **VS Code** (alongside their modern AI/ecosystem context):

### Core Philosophy & Architecture

- **Zed:** A blazing-fast, batteries-included modern GUI editor written from scratch in native Rust with GPU acceleration. Its philosophy is **zero-config modern features**—languages servers (LSP), syntax highlighting (Tree-sitter), fuzzy finding, Git integration, AI assistance, and real-time collaboration are built directly into the core application.
- **VS Code:** A highly popular, Electron-based extensible code editor built by Microsoft. Its philosophy is **modular extensibility via a massive marketplace**, where you assemble your environment using extensions (like Continue, Cline, Roo Code, or the official Vim/Neovim wrappers). (Its pure open-source equivalent is **VSCodium**).

______________________________________________________________________

### Feature-by-Feature Breakdown

| Feature / Dimension | Zed | VS Code |
| --- | --- | --- |
| **Tech Stack & Interface** | Native desktop GUI application built in Rust with GPU-accelerated rendering. | Electron framework (HTML/CSS/JS runtime wrapper). |
| **Setup & Configuration** | **Out-of-the-box ready.** Configured via clean, straightforward JSON settings files. No plugin manager required. | Highly customizable via settings.json and extensions, but requires manual configuration and extension management. |
| **Vim Emulation** | **Built-in Vim Mode** (`"vim_mode": true`). Very high quality; standard motions, operators, and visual modes work out of the box. | Relies on extensions like *VSCodeVim* or *vscode-neovim* (which embeds a real Neovim instance for unmatched fidelity). |
| **AI Integration** | **Native.** Built-in inline prompts, assistants, and direct integration with model providers/agent protocols out of the box. | Via extensions (e.g., Continue, Roo Code, Cline, or Cursor if using its fork) supporting Bring-Your-Own-Key (BYOK) and local Ollama daemons. |
| **Real-Time Collaboration** | **Native multiplayer.** Similar to Google Docs; share projects, voice chat, and see teammates' cursors instantly. | Requires extensions like *Live Share* (Microsoft proprietary service). |
| **Extensions & Ecosystem** | Growing extension marketplace (~800+ plugins), but restricted to Zed’s proprietary extension APIs. | **Massive ecosystem.** Tens of thousands of extensions covering every language, tool, theme, and remote connection workflow. |
| **Remote / SSH Editing** | Improving, but fundamentally tied to local GUI workflows. | **Flawless Remote-SSH / Dev Containers.** Seamlessly develops inside remote servers, Docker containers, and WSL environments. |
| **Resource Usage** | **Extremely lightweight for a GUI** (~140 MB idle) with buttery-smooth text rendering. | Moderate to heavy memory usage (~300–600+ MB idle depending on loaded extensions). |

______________________________________________________________________

### Strengths and Weaknesses

#### **Zed**

- **Strengths:**

- Blazing fast performance and instant startup time thanks to Rust and GPU acceleration.

- Zero configuration required to get a productive coding environment with built-in AI, LSP, and Git.

- Incredible native multiplayer pairing and real-time collaboration features.

- **Weaknesses:**

- Less extensible than VS Code; if a keybinding behavior or advanced plugin workflow isn't supported by Zed's APIs, you cannot easily script around it.

- Lacks deep remote SSH/Dev Container development maturity compared to VS Code.

#### **VS Code**

- **Strengths:**

- Absolute modular freedom with access to the largest extension marketplace in software development.

- Industry-standard Remote-SSH, WSL, and Dev Containers support for working seamlessly on remote infrastructure.

- Total flexibility for AI tooling (pairing with local Ollama daemons, custom agents like Roo Code or Cline, or BYOK cloud models).

- **Weaknesses:**

- Electron-based resource consumption (higher memory footprint).

- The "extension rabbit hole"—managing, updating, and troubleshooting dozens of extensions and configuration files.

______________________________________________________________________

### Summary Recommendation: Which Should You Choose?

- **Choose Zed if:** You want a modern, lightning-fast, distraction-free GUI editor with great Vim motions and out-of-the-box AI/collaboration features without spending hours tweaking settings or extensions.
- **Choose VS Code if:** You rely heavily on remote SSH servers, Docker/Dev Containers, complex multi-extension workflows, or advanced open-source AI agent extensions (like Roo Code, Cline, or Continue).

## References

[zed - medium](https://medium.com/search?q=zed)

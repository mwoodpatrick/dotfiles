---
type: Concept
description: ""
---

**Romacs** is a Rust-based reimplementation of an Emacs Lisp machine and editor, released in December 2026 by developer Thanos Apollo. Rather than aiming to be a drop-in fork of GNU Emacs like the older *Remacs* project, Romacs is a clean-slate rewrite built around multi-threading, GPU rendering, and native AI agent orchestration.

### Key Architecture & Features

* **Emacs Lisp VM in Rust:** Commands, modes, hooks, and live customization stay in Elisp, while hot paths—buffer storage, parsing, fuzzy finding, and rendering—run in Rust.
* **Multi-Threaded & Isolated Workers:** Buffer state uses persistent treaps/ropes with $O(1)$ immutable snapshots. Heavy tasks (network I/O, parsing, search) run on isolated child worker VMs modeled on Erlang/Racket Places rather than locking the entire UI on a single thread.
* **GPU Rendering & Embedded UI:** Frame snapshots are handed to a dedicated `wgpu` rendering thread. It also integrates a built-in CEF browser alongside code, PDFs, mail, notes, and terminals.
* **Agent-Native Workflow:** Includes native orchestration for coding agents (such as Codex, Claude, and Antigravity) accessible via an agent board (`C-x C-a a`).
* **Editing Styles:** Supports Emacs (default), Vim, and Hybrid keybindings out of the box.

### Performance & Trade-offs

* **Where it is faster:** Its cached B-tree syntax index (`syntax_index.rs`) and native Tree-sitter matching provide large speedups on specific operations—for example, `syntax-ppss` on a 40K-line C file runs ~181× faster (dropping from 108 ms in GNU Emacs to 594 µs), opening a 15 MB header drops from 1.84 s to 12.8 ms, and fuzzy-finding 5,000 files drops from 88.2 ms to 2.51 ms.
* **Where GNU Emacs is still faster:** On tight, pure-Elisp loops, GNU Emacs's native compilation (`.eln`) remains roughly 3× faster because Romacs does not include a JIT compiler.
* **Limitations:** Currently Linux-only (`x86_64` or `aarch64`, requiring glibc 2.39+, Vulkan, and Wayland or X11) and deliberately trades away full GNU Emacs compatibility and terminal support.

*(If you were thinking of the earlier incremental Rust port of GNU Emacs 25.2, that project is **Remacs**.)*

### Getting Started

You can install or build Romacs on Linux via:

```bash
curl -fsSL https://romacs.org/install.sh | bash

```

Source code and build instructions (including Nix dependency definitions in `nix/dependencies.nix`) are available at the [romacs-org/romacs GitHub repository](https://github.com/romacs-org/romacs).

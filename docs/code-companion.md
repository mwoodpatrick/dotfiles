---
type: Concept
title: Using CodeCompanion
description: "My Notes on using CodeCompanion with Ollama & Open Code"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:17:01Z }
---

# Using CodeCompanion with Ollama

<!-- TOC -->

- [Model Metadata](#model-metadata)
- [Capabilities](#capabilities)
- [Practical Takeaways](#practical-takeaways)
- [Chats](#chats)
- [How Chats Relate to Context Windows](#1-how-chats-relate-to-context-windows)
- [How Chats Are Structured](#2-how-chats-are-structured)
- [Making the Most Efficient Use of Context Space](#3-making-the-most-efficient-use-of-context-space)
- [Inline Token Count](#1-look-at-the-inline-token-count)
- [Inspect Everything Being Sent (Debug Window)](#2-inspect-everything-being-sent-debug-window)
- [Know When CodeCompanion Automatically Frees Space](#3-know-when-codecompanion-automatically-frees-space)
- [Quick Caveat for Local / Cloud Ollama Models](#4-quick-caveat-for-local--cloud-ollama-models)
- [Thinking Level](#thinking-level)
- [Set the Default in Your Adapter Config (schema)](#1-set-the-default-in-your-adapter-config-schema)
- [Change Thinking Level Per Chat Buffer](#2-change-thinking-level-per-chat-buffer)
- [Note If You Are Using an ACP Adapter](#3-note-if-you-are-using-an-acp-adapter)
- [Tool Schemas](#tool-schemas)
- [How a Tool Schema Is Defined](#how-a-tool-schema-is-defined)
- [Where Tool Schemas Come From in Practice](#where-tool-schemas-come-from-in-practice)
- [Common Gotchas](#common-gotchas)

Running the command

```bash
ollama show gpt-oss:120b-cloud
```

Gives

```text
  Model
    architecture        gptoss
    parameters          116829156672
    context length      131072
    embedding length    2880
    quantization        MXFP4

  Capabilities
    completion
    tools
    thinking
        levels     low, medium, high
        default    medium
```

Tells you the model’s architecture, scale, precision format, and supported runtime features for **`gpt-oss:120b-cloud`** (OpenAI’s open-weight `gpt-oss` 120B model accessed via Ollama’s cloud tag):

### Model Metadata

- **Architecture (`gptoss`):** Identifies the model family/engine layout Ollama uses to load weights, apply its chat/reasoning template, and run inference.
- **Parameters (`116,829,156,672`):** ~116.8B total parameters (the ~120B tier). In `gpt-oss-120b`, this is a Mixture-of-Experts (MoE) design rather than a dense 120B forward pass, so per-token compute is much lower than total weight count suggests.
- **Context length (`131072`):** Supports up to a 128K-token (131,072) context window for prompts, files, tool schemas, and reasoning traces combined.
- **Embedding length (`2880`):** The hidden/embedding dimension size used internally by the transformer representations.
- **Quantization (`MXFP4`):** Uses 4-bit microscaling floating-point quantization (specifically native to the `gpt-oss` MoE weights), cutting memory footprint dramatically compared to FP16/BF16 while preserving accuracy.

### Capabilities

- **Completion:** Standard text/chat generation.
- **Tools:** Supports function/tool calling (so harnesses like `codecompanion.nvim` can pass tool schemas if the client/endpoint wiring enables them).
- **Thinking (`low`, `medium`, `high`, default `medium`):** Supports adjustable reasoning effort per request rather than being locked to a single non-thinking or always-max-thinking mode.

### Practical Takeaways

- **What it *does* confirm:** It has enough context (131K) and advertised capabilities (`tools` + `thinking`) for agentic coding workflows.
- **What it *doesn’t* tell you:** Because of the `-cloud` tag, it doesn’t tell you your local VRAM/disk usage (inference runs remotely), rate limits/pricing, or whether a specific client’s HTTP/tool-call parser handles its reasoning + tool output cleanly.
- **Tuning tip:** Drop reasoning to `low` for quick formatting/edits and reserve `high` for harder multi-step debugging or formal proofs.

### Chats

A **chat** (in an LLM client, agent harness, or API) is a stateful, ordered transcript of turns exchanged with a model—usually containing a system/steering prompt, alternating user and assistant messages, tool calls, and tool outputs. It is not a "living memory" inside the weights; it is the payload assembled and sent to the model on each request.

______________________________________________________________________

### 1. How Chats Relate to Context Windows

A **context window** is the fixed token budget a model can attend to in a single forward pass (for example, `131072` tokens on `gpt-oss:120b-cloud` in the earlier `ollama show` output).

- **Every turn re-sends the window (or a slice of it):** On turn $N$, the client sends the active conversation history plus current overhead—not just your latest sentence.
- **Shared budget, not "chat-only" space:** Your context window has to hold:

1. System / steering instructions (e.g., `AGENTS.md`, constitution files, harness prompts)
1. Attached tool schemas (built-in tools + MCP servers)
1. Retrieved files, diffs, LSP diagnostics, or notes
1. Prior user/assistant turns and reasoning traces (if retained)
1. Headroom for the model’s next output

- **Failure modes when full:** Clients either **truncate** (drop oldest messages, causing "amnesia"), **compact/summarize** (compress history into a summary), or **error out** if the request exceeds the limit. Even before a hard overflow, long noisy transcripts degrade instruction-following and tool accuracy ("context rot").

______________________________________________________________________

### 2. How Chats Are Structured

At the wire/API level, a chat is a structured list of **role-tagged messages** (plus metadata outside the message array, like tool definitions and sampling/thinking parameters):

| Component | Role / Format | Typical Contents |
| --- | --- | --- |
| **System / Developer** | `system` / `developer` | Persona, invariants, formatting rules, repo guardrails |
| **User** | `user` | Intent, questions, pasted logs, attached file/buffer snippets |
| **Assistant** | `assistant` | Natural-language replies and/or structured tool-call requests |
| **Tool Result** | `tool` | `stdout`/`stderr`, file reads, search hits, or diff/build results tied to a call ID |
| **Request Metadata** | Outside `messages` | `tools` (JSON schemas), `model`, `temperature`, thinking/reasoning effort |

In UI/editor harnesses (like `codecompanion.nvim` markdown chat buffers or ACP-backed agents such as OpenCode), that structure is simply rendered into human-editable sections, headers, and fenced blocks—and serialized back into role-tagged turns on submit.

______________________________________________________________________

### 3. Making the Most Efficient Use of Context Space

- **Keep global rules short; put specifics in files on disk:** Treat steering/constitution docs (`AGENTS.md`, `constitution.md`) as concise invariants and pointers, rather than pasting entire specs or manuals into every chat.
- **Trim tool-schema bloat:** Only enable the toolsets and MCP servers the current task needs; verbose schemas tax every single turn.
- **Scope attachments to the blast radius:** Pass targeted line ranges, diffs, or specific files instead of dumping whole trees or huge logs (filter `stderr` to errors/warnings first).
- **Separate exploration from execution:** Do broad research or brainstorming in one thread, then start a clean chat seeded with a short handoff brief (goal, constraints, touched paths, verification command) for implementation.
- **Checkpoint & reset on phase shifts:** After a big refactor or a dead-end debugging loop, summarize the surviving state into a repo artifact/note and open a fresh chat so failed attempts don't anchor future edits.
- **Match reasoning effort to the turn:** Use lower thinking settings for routine edits/formatting and higher levels for hard multi-step debugging or formal proofs.
- **Watch out for hidden "chat" cost in multi-agent setups:** In ACP/harness workflows, sub-agents, MCP responses, and repeated file reads can consume the window faster than your own prompts—prune stale tool outputs when your client supports it.

If you want to optimize a specific setup from your workflow (like `codecompanion.nvim` + Ollama/OpenCode or long spec-driven sessions), which client are you seeing context pressure in?

In **codecompanion.nvim**, you can see how many tokens you have used directly in the chat buffer and inspect the exact payload before it is sent, though remaining capacity is handled automatically in the background rather than as a permanent "fuel gauge" unless you customize the token display.

______________________________________________________________________

### 1. Look at the Inline Token Count (Used So Far)

By default, CodeCompanion enables `show_token_count = true` in its configuration, displaying the token count in the chat buffer after each response (calculated by counting the tokens in the chat buffer after each response and before tool output is sent back).

- **Verify it is enabled:** Check your `setup()` config for `display.chat.show_token_count`:

```lua
require("codecompanion").setup({
  display = {
    chat = {
      show_token_count = true,
    },
  },
})

```

- **Customize it to show percentage or remaining tokens:** CodeCompanion exposes a `token_count` callback function (`function(tokens, adapter)`) in `display.chat`. You can override this function to format the token display however you want (for example, comparing `tokens` against your model's configured context window, such as `131072` for `gpt-oss:120b-cloud`, to print `used / max` or remaining space).

*Verification:* After sending a message in `:CodeCompanionChat`, the token count appears in the chat buffer UI next to/under the response header.

______________________________________________________________________

### 2. Inspect Everything Being Sent (Debug Window)

If you want to see *what* is consuming your context space on the next turn (including hidden system prompts, attached context items, tool schemas, and message history), open the **Debug Window** from inside the chat buffer.

- Inside the chat buffer, trigger the Debug Window via `:CodeCompanionActions` (or your mapped keybind for `debug`).
- This opens a Lua buffer showing the adapter's settings, the exact context items, and the full message history that will be sent on the next turn—you can even edit/trim it and write it back to the chat buffer.

*Verification:* The Lua debug buffer opens showing the full message array and system prompt that will go over the wire on the next submit.

______________________________________________________________________

### 3. Know When CodeCompanion Automatically Frees Space

Even without manually tracking every token, CodeCompanion actively monitors your chat buffer's token count against the model's context window and intervenes at two default thresholds:

| Threshold | Default Trigger | What CodeCompanion Does |
| --- | --- | --- |
| **Context editing** | **65%** (`0.65`) of the context window | Replaces older tool results with a short placeholder (`Tool result cleared to save context. Re-run the tool if you need this output`), keeping the conversation shape intact while dropping token usage. |
| **Compaction** | **85%** (`0.85`) of the context window | Compacts the conversation history once it crosses the upper threshold so the session can continue without hitting the hard limit. |

*(Note: If you are routing a chat buffer over **ACP** such as `opencode acp`, the external agent manages its own internal session/context compaction rather than CodeCompanion's HTTP token counter.)*

______________________________________________________________________

### 4. Quick Caveat for Local / Cloud Ollama Models

If you want accurate "remaining" math, make sure your adapter's reported context window matches what the model actually has loaded (e.g., `131072` for `gpt-oss:120b-cloud` in `ollama show`). If a model runs with a smaller runtime `num_ctx` than its maximum architecture limit, you will hit truncation or compaction earlier than the raw model spec suggests.

### Thinking Level

In **codecompanion.nvim**, you control a model's thinking/reasoning level through the adapter's **`schema`** table (permanently in your Neovim config) or directly inside the chat buffer when `show_settings` is enabled.

The exact parameter name depends on the API your adapter talks to (for example, `think` on Ollama's `/api/chat` endpoint vs. `reasoning.effort` on OpenAI Responses-style endpoints).

______________________________________________________________________

### 1. Set the Default in Your Adapter Config (`schema`)

Extend your adapter in `adapters.http` and override (or add) the reasoning parameter inside `schema`.

**For OpenAI / Copilot / Responses-style adapters** (nested `reasoning.effort` key):

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      openai = function()
        return require("codecompanion.adapters").extend("openai", {
          schema = {
            ["reasoning.effort"] = {
              default = "low", -- "low", "medium", "high"
            },
          },
        })
      end,
    },
  },
})

```

*Verification:* Send a prompt in `:CodeCompanionChat` and open the Debug Window via `:CodeCompanionActions` to confirm `reasoning = { effort = "low" }` (or your chosen value) is in the outgoing request parameters.

**For Ollama (`gpt-oss:120b-cloud`)** (where `ollama show` lists `thinking: low, medium, high`):
Because Ollama's `/api/chat` API uses the top-level `think` parameter (`"low"`, `"medium"`, `"high"`, or a boolean on some models), add `think` to your Ollama adapter's `schema` if your version of CodeCompanion doesn't expose it by default:

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      ollama = function()
        return require("codecompanion.adapters").extend("ollama", {
          schema = {
            model = {
              default = "gpt-oss:120b-cloud",
            },
            think = {
              order = 3,
              mapping = "parameters",
              type = "enum",
              desc = "Reasoning effort level for thinking models.",
              default = "medium",
              choices = {
                "low",
                "medium",
                "high",
              },
            },
          },
        })
      end,
    },
  },
})

```

*Verification:* Run `:CodeCompanionChat` with the `ollama` adapter, open the Debug Window from `:CodeCompanionActions`, and check that `think = "medium"` (or your selected value) appears in the adapter parameters sent over the wire.

______________________________________________________________________

### 2. Change Thinking Level Per Chat Buffer

To adjust the thinking level on the fly without editing your config or restarting Neovim:

1. Enable `show_settings = true` in your chat display config:

```lua
require("codecompanion").setup({
  display = {
    chat = {
      show_settings = true,
    },
  },
})

```

2. Open a chat buffer with `:CodeCompanionChat`. The adapter's `schema` options (including `model`, `temperature`, and `think` / `reasoning.effort`) appear as editable YAML frontmatter at the top of the Markdown chat buffer.
1. Edit the value directly in the buffer (e.g., change `think: medium` to `think: high`) and submit your next message.

*Verification:* You will see the response reasoning depth/latency change on the next turn, and checking the Debug Window confirms the updated value is passed in the payload.

______________________________________________________________________

### 3. Note If You Are Using an ACP Adapter (`opencode acp`)

When routing a chat buffer through an external **ACP** agent like `opencode acp`, CodeCompanion does not send HTTP `schema` parameters directly to the LLM—the ACP agent controls model selection and reasoning effort itself (configured in your OpenCode config/model settings rather than CodeCompanion's `adapters.http` schema).

### Tool Schemas

A **tool schema** is a structured description (almost always written in **JSON Schema**) sent alongside your prompt to tell an LLM what external functions it can call, when to use them, and what exact arguments they expect.

Because the model itself cannot execute code, read files, or run commands, the tool schema acts as a strict contract between your LLM client (like `codecompanion.nvim`, OpenCode, or an MCP server) and the model:

- **You send:** The prompt + the list of available tool schemas.
- **The model responds:** Either normal text, or a structured tool-call object (e.g., `name: "edit_file"`, `arguments: { ... }`) matching one of the schemas.
- **Your client executes it** and feeds the result back to the model so it can continue reasoning.

______________________________________________________________________

### How a Tool Schema Is Defined

In Ollama, OpenAI-compatible APIs, and MCP (Model Context Protocol), a tool schema is defined as a JSON object wrapping a `function` definition with three main parts: `name`, `description`, and `parameters`.

Here is a concrete example of what a tool schema looks like on the wire (for an Ollama `/api/chat` request):

```json
{
  "type": "function",
  "function": {
    "name": "edit_file",
    "description": "Replace a target string in a file with new content. Use when modifying existing code on disk.",
    "parameters": {
      "type": "object",
      "properties": {
        "path": {
          "type": "string",
          "description": "Absolute or repo-relative path to the file."
        },
        "old_text": {
          "type": "string",
          "description": "Exact existing text to find and replace."
        },
        "new_text": {
          "type": "string",
          "description": "Replacement text to write."
        },
        "create_if_missing": {
          "type": "boolean",
          "description": "Whether to create the file if it does not exist."
        }
      },
      "required": ["path", "old_text", "new_text"]
    }
  }
}

```

### Anatomy of Each Field

- **`name`:** The unique identifier the model emits when invoking the tool (e.g., `edit_file`, `run_command`).
- **`description`:** Natural-language guidance explaining *when* and *why* the model should call this tool (models rely heavily on this to choose the right tool).
- **`parameters`:** A standard **JSON Schema** object defining the arguments:
- **`type: "object"`:** Tool arguments are passed as key-value pairs.
- **`properties`:** Each parameter's name, data type (`string`, `integer`, `number`, `boolean`, `array`, `object`), optional `enum` (allowed values), and `description`.
- **`required`:** An array of parameter names the model must provide; anything omitted is optional.

### Where Tool Schemas Come From in Practice

You rarely write those raw JSON blobs by hand unless you are building a custom agent or MCP server:

- **Built-in plugin tools (`codecompanion.nvim`):** The plugin defines Lua tables with tool schemas internally and attaches them to the HTTP request when you enable tools like `edit_file` or attach `@{files}` / `@{agent}`. If a model doesn't advertise `tools` support in `ollama show`, CodeCompanion omits them.

- **MCP servers (e.g., Trilium MCP):** When an agent like OpenCode connects to an MCP server, the server automatically exposes its available tools and their JSON Schemas over `stdio` or HTTP (`/mcp`).

- **SDKs / Frameworks:** Libraries like Pydantic (Python), Zod (TypeScript), or Ollama's Python/JS SDKs let you write a typed function or class and auto-generate the JSON Schema from the type annotations and docstrings.

### Common Gotchas

- **Context window cost:** Every attached tool schema consumes tokens inside your model's context window (`131072` in `gpt-oss:120b-cloud`) on every turn. Attaching dozens of verbose MCP schemas eats into your prompt budget.
- **Description quality matters:** Ambiguous parameter descriptions are the #1 reason models pass malformed arguments or call the wrong tool.
- **Model formatting support:** Even with a valid schema, the model must be trained to emit tool calls in the exact format Ollama's template expects (which is what the `tools` capability in `ollama show` signals).

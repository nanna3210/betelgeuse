---
notionPageId: 3f5db6aa-17a8-81dd-98ff-dc24d90db708
notionPageUrl: https://app.notion.com/p/lec1-3f5db6aa17a881dd98ffdc24d90db708
notionLastEditedTime: 2026-10-10T05:59:00.000Z
obsidianLastSyncedAt: 2026-10-10T05:59:15.072Z
font: serif
small: true
fullWidth: true
---
This diagram illustrates the **architecture of a Spring AI application** that integrates with various Large Language Models (LLMs). It’s a layered design that separates high-level developer-friendly APIs from low-level provider-specific implementations.

Here’s a step-by-step breakdown:

---

### 1. Application Layer (Your Spring App)
- This is your **business logic** — typically `@Controller` and `@Service` classes.
- They **call** the `ChatClient` to interact with an LLM.

---

### 2. High-Level API (`ChatClient`)
- A **fluent, high-level API** designed for simplicity and readability.
- You can build prompts using methods like:
  - `prompt()` – starts a prompt.
  - `system()` – adds a system message (role/persona).
  - `call()` – sends a synchronous request and gets a response.
  - `stream()` – sends an asynchronous request and streams the response token by token.
- This layer **delegates** the actual communication to a `ChatModel`.

---

### 3. Low-Level Provider Interface (`ChatModel`)
- This is the **abstraction layer** that defines a common contract for all LLM providers.
- It exposes a low-level method:
  - `call(Prompt) -> ChatResponse`
- This allows Spring AI to support multiple LLM providers **without changing your application code**.

---

### 4. Concrete Implementations (Provider-specific)
Each implementation adapts the generic `ChatModel` interface to a specific LLM service:

| Implementation      | Purpose |
|----------------------|---------|
| **OpenAiChatModel**  | Connects to **OpenAI** models (GPT-4, GPT-3.5, etc.) |
| **AnthropicChatModel** | Connects to **Anthropic** models (Claude, Sonnet, etc.) – note the typo *"Dpua"* likely means **Claude**, and *"Sonet"* means **Sonnet**. |
| **OllamaChatModel**  | Connects to **Ollama**, which runs open-source models **locally** (e.g., Llama, Mistral). |

---

### In Summary:
- Your app talks to a clean, easy-to-use `ChatClient`.
- `ChatClient` uses the `ChatModel` interface.
- The actual implementation chooses which LLM provider to use.
- This makes it easy to **swap LLMs** (e.g., from OpenAI to local Ollama) with minimal code changes.

Let me know if you'd like a code example for any of these layers.
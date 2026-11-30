---
notionPageId: 3f5db6aa-17a8-8107-85df-d97854470add
notionPageUrl: https://app.notion.com/p/lec2-3f5db6aa17a8810785dfd97854470add
notionLastEditedTime: 2026-10-10T05:57:00.000Z
obsidianLastSyncedAt: 2026-10-10T05:57:11.875Z
notion_page_id: 3f5db6aa-17a8-81c1-9d6c-dad7f32c0f77
---
Here's a **Mermaid diagram** that visually explains the architecture from your Spring AI application down to the LLM providers:


![screenshot 2026-09-03 195737.png](.assets/obsidian-1796022676920/AI-Screenshot-2026-09-03-195737.png)

```mermaid
graph TD
    subgraph "Your Spring App"
        Controller["@Controller / @Service<br>(Business Logic)"]
    end

    subgraph "High-Level API"
        ChatClient["ChatClient<br>─────────────<br>• prompt()<br>• system()<br>• call() → Response<br>• stream() → Streaming Response"]
    end

    subgraph "Abstraction Layer"
        ChatModel["ChatModel (Interface)<br>─────────────<br>• call(Prompt) → ChatResponse"]
    end

    subgraph "Provider Implementations"
        OpenAI["OpenAiChatModel<br>─────────────<br>GPT-4, GPT-3.5, etc."]
        Anthropic["AnthropicChatModel<br>─────────────<br>Claude, Sonnet, etc."]
        Ollama["OllamaChatModel<br>─────────────<br>Local LLMs (Llama, Mistral)"]
    end

    subgraph "External LLM Services"
        OpenAIService["OpenAI API<br>(Cloud)"]
        AnthropicService["Anthropic API<br>(Cloud)"]
        OllamaService["Ollama Server<br>(Localhost)"]
    end

    %% Flow
    Controller -->|"calls"| ChatClient
    ChatClient -->|"delegates to"| ChatModel
    ChatModel -->|"implemented by"| OpenAI
    ChatModel -->|"implemented by"| Anthropic
    ChatModel -->|"implemented by"| Ollama

    OpenAI -->|"REST API calls"| OpenAIService
    Anthropic -->|"REST API calls"| AnthropicService
    Ollama -->|"HTTP calls"| OllamaService

    %% Styling
    classDef app fill:#e1f5fe,stroke:#01579b
    classDef high fill:#f3e5f5,stroke:#4a148c
    classDef abs fill:#fff3e0,stroke:#e65100
    classDef impl fill:#e8f5e9,stroke:#1b5e20
    classDef ext fill:#fce4ec,stroke:#b71c1c

    class Controller app
    class ChatClient high
    class ChatModel abs
    class OpenAI,Anthropic,Ollama impl
    class OpenAIService,AnthropicService,OllamaService ext
```

---

## 🔄 Sequence Flow (Alternative View)

If you prefer a **sequence diagram** showing the call order:

```mermaid
sequenceDiagram
    participant App as Your Spring App<br>(Controller/Service)
    participant Client as ChatClient<br>(Fluent API)
    participant Model as ChatModel<br>(Interface)
    participant Provider as OpenAiChatModel /<br>AnthropicChatModel /<br>OllamaChatModel
    participant LLM as External LLM<br>(OpenAI/Anthropic/Ollama)

    App->>Client: prompt().system().call()
    Client->>Model: call(Prompt)
    Model->>Provider: call(Prompt)
    Provider->>LLM: HTTP/REST API Request
    LLM-->>Provider: ChatResponse (JSON)
    Provider-->>Model: ChatResponse
    Model-->>Client: ChatResponse
    Client-->>App: String/Stream Response
```

---

## 📊 Component Responsibility Diagram

```mermaid
flowchart LR
    subgraph "Developer-Facing"
        A["Your Code<br>────────<br>• Build prompts<br>• Set system messages<br>• Handle responses"]
    end

    subgraph "Spring AI Framework"
        B["ChatClient<br>────────<br>• Fluent builder<br>• Sync/Async support<br>• Response parsing"]
        C["ChatModel<br>────────<br>• Provider abstraction<br>• Standardized I/O<br>• Error handling"]
    end

    subgraph "Provider Layer"
        D1["OpenAI<br>────────<br>• GPT models<br>• API key auth"]
        D2["Anthropic<br>────────<br>• Claude models<br>• Header-based auth"]
        D3["Ollama<br>────────<br>• Local models<br>• No API key needed"]
    end

    A -->|"uses"| B
    B -->|"delegates"| C
    C -->|"routes to"| D1
    C -->|"routes to"| D2
    C -->|"routes to"| D3
```

---

## Key Takeaways from the Diagrams:

| Layer | Responsibility | Example |
|-------|---------------|---------|
| **Your App** | Business logic | `chatClient.prompt("Hello").call()` |
| **ChatClient** | Fluent API, prompt building | `.system("You are a helper")` |
| **ChatModel** | Provider abstraction | `call(Prompt)` interface |
| **Provider** | Actual HTTP calls | OpenAI, Anthropic, Ollama |
| **LLM Service** | External AI model | GPT-4, Claude, Llama |

The beauty of this architecture is **pluggability** — you can switch from OpenAI to local Ollama by changing just the configuration, not your core code.
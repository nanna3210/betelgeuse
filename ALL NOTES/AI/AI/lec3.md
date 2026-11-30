---
notion_page_id: 3f5db6aa-17a8-81ee-9923-e1907c623af1
---
Great question! Let me dive deeper into **`OpenAiChatModel`** — it's one of the concrete implementations of the `ChatModel` interface that specifically handles communication with **OpenAI's API**.

## What is OpenAiChatModel?

`OpenAiChatModel` is a **Spring AI class** that:
- Implements the `ChatModel` interface
- Handles all the low-level communication with OpenAI's REST API
- Converts between Spring AI's `Prompt` objects and OpenAI's request/response formats
- Manages authentication, headers, and error handling

---

## How It Works Under the Hood

```mermaid
sequenceDiagram
    participant App as Your Code
    participant Client as ChatClient
    participant Model as OpenAiChatModel
    participant OpenAI as OpenAI API

    App->>Client: prompt("Hello").call()
    Client->>Model: call(Prompt)
    
    Note over Model: Converts Prompt →<br>OpenAI request format
    
    Model->>OpenAI: POST /v1/chat/completions<br>{<br>  "model": "gpt-4",<br>  "messages": [...],<br>  "temperature": 0.7<br>}
    
    OpenAI-->>Model: JSON Response<br>{<br>  "choices": [{<br>    "message": {"content": "Hi!"}<br>  }]<br>}
    
    Note over Model: Parses JSON →<br>ChatResponse
    
    Model-->>Client: ChatResponse
    Client-->>App: "Hi!"
```

---

## Key Features of OpenAiChatModel

| Feature | Description |
|---------|-------------|
| **Model Support** | GPT-4, GPT-4 Turbo, GPT-3.5 Turbo, GPT-4o, etc. |
| **Authentication** | Uses API key (Bearer token) |
| **Request Building** | Converts `Prompt` → OpenAI's `messages` array |
| **Response Parsing** | Parses OpenAI JSON → `ChatResponse` |
| **Streaming** | Supports SSE (Server-Sent Events) for token-by-token streaming |
| **Options** | Configurable: temperature, max_tokens, top_p, frequency_penalty, etc. |
| **Retry/Error** | Handles rate limiting, timeouts, and API errors |

---

## Configuration Example

```yaml
# application.yml
spring:
  ai:
    openai:
      api-key: ${OPENAI_API_KEY}
      model: gpt-4
      temperature: 0.7
      max-tokens: 1000
```

```java
@Configuration
public class AiConfig {
    
    @Bean
    public OpenAiChatModel openAiChatModel() {
        var api = new OpenAiApi(System.getenv("OPENAI_API_KEY"));
        var options = OpenAiChatOptions.builder()
            .withModel("gpt-4")
            .withTemperature(0.7)
            .withMaxTokens(1000)
            .build();
        return new OpenAiChatModel(api, options);
    }
}
```

---

## Using OpenAiChatModel Directly (Low-Level)

```java
@Service
public class AiService {
    
    private final OpenAiChatModel chatModel;
    
    public AiService(OpenAiChatModel chatModel) {
        this.chatModel = chatModel;
    }
    
    public String directCall() {
        // Build a Prompt
        var systemMessage = new SystemMessage("You are a helpful assistant");
        var userMessage = new UserMessage("What is Spring AI?");
        var prompt = new Prompt(List.of(systemMessage, userMessage));
        
        // Call OpenAI directly
        ChatResponse response = chatModel.call(prompt);
        
        // Extract the response
        return response.getResult().getOutput().getContent();
    }
}
```

---

## What OpenAiChatModel Does Behind the Scenes

### 1. **Request Transformation**
```java
// Spring AI Prompt
Prompt {
  messages: [
    SystemMessage("You are helpful"),
    UserMessage("Hello")
  ],
  options: { temperature: 0.7 }
}

// ↓ Converted to OpenAI Request ↓

POST /v1/chat/completions
{
  "model": "gpt-4",
  "messages": [
    {"role": "system", "content": "You are helpful"},
    {"role": "user", "content": "Hello"}
  ],
  "temperature": 0.7
}
```

### 2. **Response Transformation**
```java
// OpenAI Response
{
  "id": "chatcmpl-123",
  "choices": [{
    "index": 0,
    "message": {
      "role": "assistant",
      "content": "Hi there!"
    },
    "finish_reason": "stop"
  }]
}

// ↓ Converted to Spring AI Response ↓

ChatResponse {
  result: Generation {
    output: AssistantMessage("Hi there!")
  },
  metadata: { id: "chatcmpl-123", ... }
}
```

---

## Comparison with Other Providers

| Feature | OpenAiChatModel | AnthropicChatModel | OllamaChatModel |
|---------|-----------------|-------------------|-----------------|
| **API Format** | OpenAI API | Anthropic API | Ollama API |
| **Auth** | API Key (Bearer) | API Key (x-api-key) | None (local) |
| **Models** | GPT-4, GPT-3.5 | Claude, Sonnet | Llama, Mistral |
| **Cost** | Paid (per token) | Paid (per token) | Free (local) |
| **Internet** | Required | Required | Optional |
| **Response Format** | chat.completion | Text/JSON | JSON |

---

## Common Use Cases

```java
// 1. Basic chat
String response = openAiChatModel.call(
    new Prompt("Tell me a joke")
).getResult().getOutput().getContent();

// 2. With system prompt
var messages = List.of(
    new SystemMessage("You are a pirate"),
    new UserMessage("Introduce yourself")
);
String pirateResponse = openAiChatModel.call(new Prompt(messages))
    .getResult().getOutput().getContent();

// 3. Streaming (token by token)
Flux<ChatResponse> stream = openAiChatModel.stream(
    new Prompt("Write a poem about Java")
);
stream.subscribe(response -> {
    String token = response.getResult().getOutput().getContent();
    System.out.print(token);
});

// 4. With custom options
var options = OpenAiChatOptions.builder()
    .withTemperature(0.9)
    .withMaxTokens(500)
    .build();
String creative = openAiChatModel.call(
    new Prompt("Write a story", options)
).getResult().getOutput().getContent();
```

---

## Why Use OpenAiChatModel?

✅ **Pros:**
- Access to state-of-the-art GPT models
- Well-documented and stable API
- Fast response times
- Supports advanced features (functions, tools)

❌ **Cons:**
- Costs money per API call
- Requires internet connection
- API key must be kept secure
- Rate limits apply

---

## In Summary

`OpenAiChatModel` is the **bridge** between your Spring app and OpenAI's GPT models. It handles:
- ✅ Authentication
- ✅ Request/Response conversion
- ✅ Error handling
- ✅ Streaming
- ✅ Configuration management

You typically don't interact with it directly — instead, you use the higher-level `ChatClient` API, which delegates to `OpenAiChatModel` behind the scenes. This keeps your code clean and provider-agnostic!

Would you like to see how to switch from OpenAI to another provider like Anthropic or Ollama with minimal code changes?
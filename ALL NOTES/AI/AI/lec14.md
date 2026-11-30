---
notion_page_id: 3f5db6aa-17a8-810a-9372-fe3cc8a37f60
---
LLMs are stateless by default — each call is a fresh start with no memory of what came before. Spring AI's Chat Memory abstraction solves this by storing and managing conversation history, so the model can reference past exchanges when generating new responses.

### 🧠 How Chat Memory Works

Spring AI separates two concerns:

- **ChatMemory** decides *which* messages to keep and feed back to the model for context.
- **ChatMemoryRepository** is the storage engine that persists messages behind the scenes .

The default implementation uses **`MessageWindowChatMemory`** with an **`InMemoryChatMemoryRepository`**. It keeps a sliding window of the most recent messages (default: 20) and preserves system messages even when older ones are evicted .

### 💾 Memory Storage Options

| Repository | Persistence | Best For |
| :--- | :--- | :--- |
| **`InMemoryChatMemoryRepository`** | Lost on restart | Development, stateless demos |
| **`JdbcChatMemoryRepository`** | Survives restarts | Production apps, horizontal scaling  |
| **`CassandraChatMemoryRepository`** | Survives restarts | High availability, TTL-based cleanup  |
| **`Neo4jChatMemoryRepository`** | Survives restarts | Graph-based relationship queries  |

The critical production limitation: **`InMemoryChatMemoryRepository` loses all conversations on restart and doesn't work across multiple app instances** .

### 💻 Using Chat Memory with ChatClient

The `MessageChatMemoryAdvisor` is what actually injects memory into your prompts. It retrieves past messages, prepends them to the current request, and saves the new exchange back to memory .

```java
// Build ChatClient with memory advisor
ChatClient chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
    .build();

// Pass a conversation ID to scope memory to a specific user/session
String response = chatClient.prompt()
    .user("What did I just ask about?")
    .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, "user-123"))
    .call()
    .content();
```

Each request with the same `conversationId` retrieves the prior history for that session .

### ⚙️ Persisting Memory with JDBC

To survive restarts, swap the repository:

```java
// Add dependency: spring-ai-starter-model-chat-memory-repository-jdbc

// Auto-configured JdbcChatMemoryRepository uses your existing DataSource
ChatMemory chatMemory = MessageWindowChatMemory.builder()
    .chatMemoryRepository(chatMemoryRepository)
    .build();
```

Spring AI can auto-create the `SPRING_AI_CHAT_MEMORY` table on startup. Control this with:

```properties
spring.ai.chat.memory.repository.jdbc.initialize-schema=always
```

For production, set it to `never` and manage the schema via Flyway or Liquibase .

### ⚠️ Important Caveats

**Chat Memory ≠ Chat History.** ChatMemory stores only the subset of messages needed for model context. For a full audit trail of every message, use a separate persistence design .

**JSON response formats break memory.** If you use `ResponseFormat.Type.JSON_OBJECT` with `MessageChatMemoryAdvisor`, the advisor stores the raw JSON string as the assistant message. On reload, the model sees its own past responses as JSON envelopes instead of natural language, causing context loss. Normalize the response text before storing it in memory .

**VectorStoreChatMemoryAdvisor has a security note.** It interpolates user-controlled content into system prompt text. Spring AI wraps retrieved content in typed XML elements and instructs the model to treat it as historical data, but this is convention-level, not a hard guarantee. For agentic configurations with tool access, prefer `MessageChatMemoryAdvisor` .
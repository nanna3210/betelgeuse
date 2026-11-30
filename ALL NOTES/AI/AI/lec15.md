---
notion_page_id: 3f5db6aa-17a8-8130-9f59-ef684747f8a0
---
LLMs are stateless by default, so Spring AI's Chat Memory provides the storage and retrieval layer to let your ChatClient "remember" past interactions.

### 🧠 How Chat Memory Works

The memory system is split into two clear responsibilities:

*   **ChatMemory**: Decides *what* to store. The default implementation is `MessageWindowChatMemory`, which keeps a bounded window of recent messages (default 20) and preserves system messages even when older ones are evicted.
*   **ChatMemoryRepository**: Defines the contract for *how* messages are stored and retrieved.

You can store memory in different places depending on your persistence needs:

| Repository | Persistence | Best For |
| :--- | :--- | :--- |
| **`InMemoryChatMemoryRepository`** | Lost on restart | Development and demos (this is the default) |
| **`JdbcChatMemoryRepository`** | Survives restarts | Production apps needing a relational database (PostgreSQL, MySQL, etc.) |

### 💬 Making ChatClient "Remember" with Advisors

Advisors are the mechanism that actually connects your memory store to the ChatClient. They intercept the request, inject the relevant history, and save new messages back.

The built-in `MessageChatMemoryAdvisor` stores chat as a list of structured messages and injects past messages directly into the prompt. This lets the LLM "see" the full chat history like a real chat log.

**Example Configuration:**

```java
// Build the ChatClient with a memory advisor
ChatClient chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(MessageChatMemoryAdvisor.builder(chatMemory).build())
    .build();

// Pass a conversation ID to scope memory to a specific user/session
String response = chatClient.prompt()
    .user("My name is Alice.")
    .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, "user-123"))
    .call()
    .content();
```

The advisor retrieves past messages for `"user-123"` and prepends them to your prompt before sending it to the model.

### ⚠️ Important Note on PromptChatMemoryAdvisor

You mentioned **`PromptChatMemoryAdvisor`** in your notes. This advisor converted memory into plain text and appended it to the system prompt. **It has been deprecated and removed in Spring AI 2.0.0-M6**. You should use **`MessageChatMemoryAdvisor`** instead, as it maintains the structured conversation history.
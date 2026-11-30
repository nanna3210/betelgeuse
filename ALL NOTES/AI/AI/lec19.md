---
notion_page_id: 3f5db6aa-17a8-8126-b04d-f22933f9d073
---
## `ChatMemoryRepository` in Spring AI

`ChatMemoryRepository` is the storage layer responsible for persisting and retrieving conversation messages.

Think of it this way:

- `ChatMemoryRepository` → Where messages are stored.
    
- `ChatMemory` → Manages conversation history.
    
- `MessageChatMemoryAdvisor` → Connects memory to the `ChatClient`.
    

### 1. How they work together

ChatClient

MessageChatMemoryAdvisor

ChatMemory

MessageWindowChatMemory

ChatMemoryRepository

Stores and retrieves messages

### 2. Default implementation

Java

```
InMemoryChatMemoryRepository
```

This implementation stores messages in application memory.

It is useful for development and simple applications, but it is not durable storage.

### 3. Repository interface

Conceptually, a repository supports operations such as:

Java

```
public interface ChatMemoryRepository {

    List<String> findConversationIds();

    List<Message> findByConversationId(
        String conversationId
    );

    void saveAll(
        String conversationId,
        List<Message> messages
    );

    void deleteByConversationId(
        String conversationId
    );
}
```

This is illustrative pseudocode; exact method signatures vary by Spring AI version.

### 4. Simple example

Suppose you send:

```
Conversation ID: chat-101
User: My name is Nav.
AI: Hello, Nav!
```

The repository stores messages associated with `chat-101`.

Later, when you ask:

```
Conversation ID: chat-101
User: What is my name?
```

The memory implementation can retrieve the previous messages using that conversation ID.

Key takeaway: `ChatMemoryRepository` is the underlying message-storage abstraction. `MessageWindowChatMemory` manages the history window, and the advisor makes that memory available to the LLM.
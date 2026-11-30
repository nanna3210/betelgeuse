---
notion_page_id: 3f5db6aa-17a8-810b-b3b4-f7ad936653d9
---
In **Spring AI**, this:

```java
chatClient.prompt()
          .advisors()
```

means:

> **"Start building a chat request, and configure the Advisors that should participate in processing this request."**

Think of an **Advisor** as middleware/interceptor around your AI call.

### Basic flow

```text
chatClient
    │
    ▼
.prompt()
    │
    ▼
.advisors(...)
    │
    │  Add request-specific advisors
    ▼
.user("...")
    │
    ▼
.call()
    │
    ▼
Advisor chain
    │
    ▼
ChatModel / LLM
    │
    ▼
Response
```

For example, with chat memory:

```java
chatClient.prompt()
    .advisors(
        MessageChatMemoryAdvisor.builder(chatMemory).build()
    )
    .user("What did I ask you earlier?")
    .call()
    .content();
```

Here the Advisor can modify/enrich the request **before it reaches the model**.

---

## Why do we need Advisors?

Suppose you want conversation memory.

Without an advisor:

```java
chatClient
    .prompt()
    .user("What is my name?")
    .call();
```

The model only receives the current request.

With a memory advisor:

```java
chatClient
    .prompt()
    .advisors(
        MessageChatMemoryAdvisor.builder(chatMemory).build()
    )
    .user("What is my name?")
    .call();
```

The advisor can retrieve relevant previous messages and add them to the request.

Conceptually:

```text
User:
"What is my name?"

        ↓

MessageChatMemoryAdvisor
        │
        ├── Retrieve conversation history
        │
        └── Add previous messages
                ↓
        ┌───────────────────────┐
        │ Previous conversation │
        │ User: My name is Nav  │
        │ AI: Nice to meet you  │
        │                       │
        │ Current user message  │
        │ User: What is my name?│
        └───────────────────────┘
                ↓
             ChatModel
                ↓
        "Your name is Nav."
```

---

## `.advisors()` has two common forms

### 1. Pass Advisor objects

```java
chatClient.prompt()
    .advisors(
        memoryAdvisor,
        loggingAdvisor
    )
    .user("Explain Kafka")
    .call();
```

You're saying:

> "For this particular request, use these advisors."

---

### 2. Configure Advisor parameters

This is especially important for memory.

For example:

```java
chatClient.prompt()
    .advisors(advisorSpec -> advisorSpec
        .param("conversationId", "123")
    )
    .user("Hello")
    .call();
```

The advisor can use the parameter:

```text
conversationId = 123
```

to determine **which conversation's memory** should be retrieved.

This connects directly to the conversation-ID concept you were asking about earlier.

---

# `.advisors()` vs `.user()`

They operate at different levels:

```java
chatClient.prompt()
    .advisors(memoryAdvisor)
    .user("Explain Kafka")
    .call();
```

Think:

```text
.prompt()
   │
   ├── .advisors()
   │       ↓
   │   "How should this request be processed?"
   │
   └── .user()
           ↓
       "What is the user asking?"
```

So:

**`.user()` = the actual user's message**

**`.advisors()` = additional processing/context/instructions around that message**

And `.call()` is where the whole configured request is executed.
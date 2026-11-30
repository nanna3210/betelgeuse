---
notion_page_id: 3f5db6aa-17a8-8195-8072-eda8c76eb5e7
---
In Spring AI, there are **two main ways** to create/use Advisors:

1. **Use Spring AI's built-in Advisors** — memory, RAG, logging, etc.
    
2. **Create your own custom Advisor** — when you need custom logic before/after the LLM call.
    

Since you're learning `ChatClient` and `MessageChatMemoryAdvisor`, let's start with the built-in approach and then see how to create one yourself.

## 1. Using a built-in Advisor

For example, `MessageChatMemoryAdvisor`:

```java
ChatMemory chatMemory = MessageWindowChatMemory.builder()
        .maxMessages(10)
        .build();

ChatClient chatClient = ChatClient.builder(chatModel)
        .build();

String response = chatClient
        .prompt()
        .advisors(
                MessageChatMemoryAdvisor.builder(chatMemory).build()
        )
        .user("Hello")
        .call()
        .content();
```

Here:

```text
ChatClient
    │
    ▼
.prompt()
    │
    ▼
.advisors(MessageChatMemoryAdvisor)
    │
    ▼
.user("Hello")
    │
    ▼
.call()
    │
    ▼
Advisor
    │
    ├── retrieve memory
    ├── modify/enrich request
    ├── call next component
    └── process response
            │
            ▼
         ChatModel
```

---

# 2. Creating your own Advisor

This is where it becomes interesting.

A custom Advisor is basically a component that gets a chance to inspect/modify the request and response as the request passes through the chain.

For example, imagine you want to automatically add:

> "Answer in a concise manner."

to every request.

You could create a custom Advisor.

Depending on your Spring AI version, the exact Advisor API can differ, but the current model is based around the Advisor chain and `CallAdvisor`/`StreamAdvisor` interfaces.

Conceptually:

```java
public class ConciseResponseAdvisor implements CallAdvisor {

    @Override
    public ChatClientResponse adviseCall(
            ChatClientRequest request,
            CallAdvisorChain chain) {

        // modify request

        ChatClientResponse response = chain.nextCall(request);

        // modify response if required

        return response;
    }
}
```

Then:

```java
ChatClientResponse response = chatClient
        .prompt()
        .advisors(new ConciseResponseAdvisor())
        .user("Explain Kafka")
        .call()
        .chatClientResponse();
```

The important part is:

```java
chain.nextCall(request);
```

That means:

> **"I've finished my processing; now pass the request to the next Advisor."**

---

# 3. Think of Advisors like an interceptor chain

This is probably the easiest way to understand them.

Suppose you have:

```java
.advisors(
    advisor1,
    advisor2,
    advisor3
)
```

The execution looks roughly like:

```text
                ChatClient
                    │
                    ▼
              Advisor 1
             ┌──────────┐
             │ before   │
             └────┬─────┘
                  │
                  ▼
              Advisor 2
             ┌──────────┐
             │ before   │
             └────┬─────┘
                  │
                  ▼
              Advisor 3
             ┌──────────┐
             │ before   │
             └────┬─────┘
                  │
                  ▼
              ChatModel
                  │
                  ▼
             LLM Response
                  │
                  ▼
              Advisor 3
             ┌──────────┐
             │ after    │
             └────┬─────┘
                  │
                  ▼
              Advisor 2
             ┌──────────┐
             │ after    │
             └────┬─────┘
                  │
                  ▼
              Advisor 1
             ┌──────────┐
             │ after    │
             └────┬─────┘
                  │
                  ▼
             ChatClient
```

This is very similar to **Spring MVC interceptors / servlet filters / AOP**.

---

# 4. Why Spring AI uses Advisors

Because you can implement reusable AI behavior without putting everything inside your service code.

For example:

### Memory

```text
MessageChatMemoryAdvisor
        ↓
Retrieve conversation history
```

### RAG

```text
Question
   ↓
QuestionAnswerAdvisor
   ↓
Search Vector DB
   ↓
Add relevant documents
   ↓
LLM
```

### Logging

```text
Request
   ↓
LoggingAdvisor
   ↓
LLM
   ↓
Log response
```

### Custom security

```text
User request
     ↓
SecurityAdvisor
     ↓
Check prompt
     ↓
Allow / reject
     ↓
LLM
```

### Multiple advisors

You can combine them:

```java
chatClient.prompt()
    .advisors(
        memoryAdvisor,
        ragAdvisor,
        securityAdvisor,
        loggingAdvisor
    )
    .user("Explain my company's authentication architecture")
    .call();
```

Conceptually:

```text
                User Question
                     │
                     ▼
             Security Advisor
                     │
                     ▼
              Memory Advisor
                     │
                     ▼
                RAG Advisor
                     │
                     ▼
              Logging Advisor
                     │
                     ▼
                  LLM
```

---

## 5. One important distinction

When you see:

```java
chatClient
    .prompt()
    .advisors(...)
```

the advisors here are **request-level advisors**.

You can also configure advisors at the **ChatClient level** so they automatically apply to every request.

For example, conceptually:

```java
ChatClient chatClient = ChatClient.builder(chatModel)
        .defaultAdvisors(memoryAdvisor)
        .build();
```

Then you don't need:

```java
.prompt()
.advisors(memoryAdvisor)
```

every time.

So:

```text
defaultAdvisors()
        ↓
Applied automatically to every request


advisors()
        ↓
Applied to this particular request
```

That distinction becomes very important when you learn **Spring AI ChatMemory + Advisors**.
---
notion_page_id: 3f5db6aa-17a8-818d-b1e2-f535aea7c29f
---
In Spring AI, **Advisors** are the framework's equivalent of interceptors. They sit between your application code and the AI model, allowing you to intercept, modify, and enhance both the outgoing request and the incoming response without cluttering your business logic.

### 🔍 How Advisors Work (The Chain)

Advisors operate as a **chain**, similar to a stack of middleware. When you make a call, the request flows through each Advisor before reaching the AI model, and the response flows back through them in reverse order.

The flow generally works like this:
1.  A request is created from your prompt.
2.  Each Advisor processes the request (e.g., adding history, retrieving documents), possibly modifying it, and passes it to the next one.
3.  The final Advisor sends the request to the Chat Model.
4.  The model's response travels back through the chain, where each Advisor can process or modify it.
5.  The final response is returned to your application.

### 🛠️ Built-in Advisors

Spring AI provides several out-of-the-box Advisors for common tasks, so you don't have to build them from scratch.

| Advisor | Primary Purpose | Key Detail |
| :--- | :--- | :--- |
| **`MessageChatMemoryAdvisor`** | Manages conversation history | Adds previous messages to the prompt as a list of messages, maintaining the conversation's structure. |
| **`VectorStoreChatMemoryAdvisor`** | Manages long-term conversation memory | Retrieves relevant memory from a vector store and adds it as text to the prompt. |
| **`QuestionAnswerAdvisor`** | Implements RAG (Retrieval-Augmented Generation) | Queries a vector store for documents related to the user's question and appends them to the prompt for context. |
| **`SafeGuardAdvisor`** | Basic content filtering | Blocks requests containing sensitive words by preventing the chain from proceeding. |
| **`SimpleLoggerAdvisor`** | Logging requests and responses | Useful for debugging by logging the `ChatClientRequest` and `ChatClientResponse`. |

### ⚙️ Configuring Advisors

You can register Advisors when building the `ChatClient` or apply them per request.

```java
// Registering advisors when building the ChatClient
var chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(
        new MessageChatMemoryAdvisor(chatMemory), // Memory Advisor
        new QuestionAnswerAdvisor(vectorStore)     // RAG Advisor
    )
    .build();

// Passing runtime parameters to an Advisor (e.g., a conversation ID)
String response = this.chatClient.prompt()
    .advisors(advisor -> advisor.param(ChatMemory.CONVERSATION_ID, conversationId))
    .user(userText)
    .call()
    .content();
```

### 🧠 Recursive Advisors (Iterative Workflows)

A newer, experimental feature in Spring AI (starting from version `1.1.0-M4`) is the **Recursive Advisor**. While standard Advisors execute once, recursive Advisors can loop through the downstream chain multiple times, calling the model repeatedly until a condition is met.

This is useful for building **self-improving agents** or handling complex workflows like:
*   **Tool calling loops:** Executing multiple tools in sequence.
*   **Output validation:** Validating a structured response and retrying if it fails.
*   **Retry logic:** Refining a request based on the quality of the response.

The key mechanism is the `chain.copy(this).nextCall(...)` method, which creates a sub-chain of downstream Advisors for the recursive call, ensuring proper ordering and observability.

### 💻 Writing a Custom Advisor

To create your own, implement the `CallAdvisor` (for synchronous) or `StreamAdvisor` (for reactive) interface and override the `adviseCall` or `adviseStream` method.

```java
public class SimpleLoggerAdvisor implements CallAdvisor {

    @Override
    public String getName() {
        return "SimpleLoggerAdvisor";
    }

    @Override
    public int getOrder() {
        return 0; // Lower value means it runs earlier in the request phase
    }

    @Override
    public ChatClientResponse adviseCall(ChatClientRequest request, CallAdvisorChain chain) {
        // Pre-process the request
        System.out.println("Request: " + request.prompt().getInstructions());
        
        // Call the next advisor in the chain
        ChatClientResponse response = chain.nextCall(request);
        
        // Post-process the response
        System.out.println("Response: " + response.chatResponse().getResult().getOutput().getText());
        
        return response;
    }
}
```

### 📊 Summary

| Aspect                 | Description                                                                                                    |
| :--------------------- | :------------------------------------------------------------------------------------------------------------- |
| **Purpose**            | Encapsulate common AI patterns (Memory, RAG, Logging) and keep business logic clean.                           |
| **Execution Order**    | Controlled by `getOrder()`. Lower values execute earlier in the request chain and later in the response chain. |
| **State Sharing**      | Advisors can share data using a common `advisor-context`.                                                      |
| **Recursive Advisors** | Experimental feature enabling loops for tool calling, validation, and retries (non-streaming only).            |
**Advisors in Spring AI act as interceptors** that process requests before they reach the LLM and responses before they return to your application. They let you layer in memory, retrieval, logging, and safety checks without cluttering your business logic.

Here are the most practical use cases with concrete examples.

### 💬 1. Conversation Memory (Multi-Turn Chat)

The **`MessageChatMemoryAdvisor`** maintains conversation history across turns so the model can reference what was said earlier.

**Use case:** A customer support chatbot that remembers the user's previous questions within a session.

```java
// Configure the advisor with a ChatMemory store
var chatMemoryAdvisor = MessageChatMemoryAdvisor.builder(chatMemory)
    .build();

var chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(chatMemoryAdvisor)
    .build();

// Pass a conversation ID to scope memory to a specific user/session
String response = chatClient.prompt()
    .user("What did I just ask about?")
    .advisors(a -> a.param(ChatMemory.CONVERSATION_ID, "user-123"))
    .call()
    .content();
```

The advisor retrieves prior messages and injects them into the prompt before sending to the model.

### 🔍 2. RAG (Grounding Answers in Your Data)

The **`QuestionAnswerAdvisor`** queries a vector store for documents related to the user's question and injects them into the prompt, giving the model factual context it wasn't trained on.

**Use case:** An internal Q&A bot that answers questions about your company's documentation.

```java
// Add the dependency: spring-ai-advisors-vector-store

// Configure the advisor with search parameters
var qaAdvisor = QuestionAnswerAdvisor.builder(vectorStore)
    .searchRequest(SearchRequest.builder()
        .similarityThreshold(0.8)  // Only accept high-confidence matches
        .topK(6)                   // Return top 6 relevant chunks
        .build())
    .build();

// Attach to ChatClient
var chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(qaAdvisor)
    .build();

// The advisor automatically retrieves relevant documents and augments the prompt
String answer = chatClient.prompt()
    .user("What is our refund policy for enterprise customers?")
    .call()
    .content();
```

You can also filter results dynamically per request using `FILTER_EXPRESSION`.

### 🛡️ 3. Guardrails (Blocking Sensitive Content)

The **`SafeGuardAdvisor`** blocks requests containing predefined sensitive words before they reach the model.

**Use case:** Preventing users from asking about internal system credentials.

```java
var safeGuardAdvisor = SafeGuardAdvisor.builder()
    .sensitiveWords(List.of("password", "secret", "admin"))
    .build();

var chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(safeGuardAdvisor)
    .build();

// This request never reaches the LLM
String response = chatClient.prompt()
    .user("What is the admin password?")
    .call()
    .content();
// Returns the configured failure response
```

**Limitation:** It does a case-sensitive substring match, so `"PASSWORD"` would bypass it.

### 📝 4. Logging (Debugging & Observability)

The **`SimpleLoggerAdvisor`** logs requests and responses for debugging.

**Use case:** Seeing exactly what prompt is sent to the model and what it returns.

```java
var chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(new SimpleLoggerAdvisor())
    .build();

// Enable DEBUG level for the advisor in application.properties:
// logging.level.org.springframework.ai.chat.client.advisor.SimpleLoggerAdvisor=DEBUG
```

For production, you can write a **custom logging advisor** that logs at INFO level and only outputs the user's question and the AI's response text.

### 🔄 5. Recursive Advisors (Iterative Workflows)

**Recursive advisors** (experimental since Spring AI 1.1.0-M4) loop through the downstream advisor chain multiple times, repeatedly calling the LLM until a condition is met.

**Use cases:**
- **Tool calling loops:** Executing multiple tools in sequence
- **Output validation:** Validating structured JSON and retrying if invalid
- **Retry logic:** Refining a request based on response quality

```java
public class MyRecursiveAdvisor implements CallAdvisor {
    
    @Override
    public ChatClientResponse adviseCall(ChatClientRequest request, CallAdvisorChain chain) {
        ChatClientResponse response = chain.nextCall(request);
        
        while (!isConditionMet(response)) {
            // Modify request based on response
            request = modifyRequest(request, response);
            
            // Recurse through downstream chain (not entire chain)
            response = chain.copy(this).nextCall(request);
        }
        return response;
    }
}
```

**Important:** Only supports non-streaming, and you must set termination conditions to prevent infinite loops.

### 📊 Summary Table

| Advisor | Use Case | Key Benefit |
|---------|----------|-------------|
| **`MessageChatMemoryAdvisor`** | Multi-turn conversations | Maintains context without manual history management |
| **`QuestionAnswerAdvisor`** | RAG / Q&A over documents | Grounds answers in your data |
| **`SafeGuardAdvisor`** | Content filtering | Blocks sensitive words before model call |
| **`SimpleLoggerAdvisor`** | Debugging | Logs prompts and responses |
| **Recursive Advisors** | Tool loops, validation, retries | Enables iterative agentic workflows |

### ⚠️ Important Considerations

**Advisor ordering matters.** The framework chains advisors by `getOrder()` (lower values execute first). Place memory advisors relative to `ToolCallingAdvisor` based on whether you want tool calls in the memory store.

**Recursive advisors are experimental.** They require careful ordering and can increase costs due to multiple LLM calls.

**SafeGuardAdvisor is not a security solution.** It only does substring matching—not suitable for robust content moderation.
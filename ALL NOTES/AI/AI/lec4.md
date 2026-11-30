---
notion_page_id: 3f5db6aa-17a8-81dd-aed1-cf2fc45c51cd
font: serif
---
Excellent question! Let me break down **all these key components** in Spring AI's chat architecture. I'll explain each one and how they work together.

---

## 📚 Complete Component Breakdown

```mermaid
graph TB
    subgraph "Your Application"
        App[Your Service/Controller]
    end
    
    subgraph "High-Level API"
        Client[ChatClient Interface]
        Default[DefaultChatClient<br>Implementation]
        Builder[ChatClient.Builder<br>Fluent Builder]
    end
    
    subgraph "Core Models"
        Prompt[Prompt<br>Request Object]
        Response[ChatResponse<br>Response Object]
        Message[Message<br>System/User/Assistant]
        Gen[Generation<br>Individual Response]
    end
    
    subgraph "Provider Layer"
        Model[ChatModel Interface]
        OpenAI[OpenAiChatModel]
    end
    
    App --> Builder
    Builder -->|builds| Default
    Default -->|implements| Client
    Default -->|uses| Model
    Model -->|call| OpenAI
    Default -->|creates| Prompt
    Default -->|receives| Response
    Response -->|contains| Gen
    Gen -->|contains| Message
```

---

## 1️⃣ **ChatClient Interface**

### What It Is
The **high-level API** that your application code uses. It provides a fluent, user-friendly way to interact with LLMs.

### Interface Definition
```java
public interface ChatClient {
    // Core methods
    ChatResponse call(Prompt prompt);
    ChatResponse call(String userMessage);
    Flux<ChatResponse> stream(Prompt prompt);
    Flux<ChatResponse> stream(String userMessage);
    
    // Builder for creating instances
    static Builder builder(ChatModel chatModel) {
        return new DefaultChatClient.Builder(chatModel);
    }
    
    // Fluent API entry point
    ChatClientRequestSpec prompt();
    
    interface Builder {
        Builder defaultSystem(String systemText);
        Builder defaultOptions(ChatOptions options);
        ChatClient build();
    }
}
```

### Usage Example
```java
@Autowired
private ChatClient chatClient; // Injected

public String simpleUse() {
    // Method 1: Direct call with string
    ChatResponse response = chatClient.call("What is Java?");
    return response.getResult().getOutput().getContent();
    
    // Method 2: Fluent API
    return chatClient.prompt()
        .system("You are a Java expert")
        .user("Explain Spring Boot")
        .call()
        .content();
}
```
In this Spring AI code:

```java
return chatClient.prompt()
        .system("You are a Java expert")
        .user("Explain Spring Boot")
        .call()
        .content();
```

`system()` and `user()` represent **different types of messages sent to the LLM**.

### 1. `.system()` — Instructions for the AI

```java
.system("You are a Java expert")
```

This tells the AI **how it should behave**.

Think of it as a **role/instruction** given to the model before the actual question.

For example:

```java
.system("You are a Java expert. Explain concepts with simple examples.")
```

You're basically saying:

> "Before answering my questions, follow these rules and behave like this."

System messages generally have **higher priority** than user messages.

---

### 2. `.user()` — The actual question/request

```java
.user("Explain Spring Boot")
```

This is the **actual request from the user**.

So the model receives something conceptually like:

```text
SYSTEM:
You are a Java expert.

USER:
Explain Spring Boot.
```

And the model generates something like:

```text
Spring Boot is a framework built on top of Spring
that makes it easier to create Java applications...
```

---

### Simple analogy

Imagine you're talking to a teacher:

**System:**

> "You are a Java teacher. Explain things to beginners with examples."

**User:**

> "Explain Spring Boot."

The first tells the teacher **how to answer**; the second tells the teacher **what to answer**.

### In Spring AI

|Method|Purpose|Example|
|---|---|---|
|`.system()`|Defines behavior, role, rules, context|`"You are a Java expert"`|
|`.user()`|Provides the user's actual request|`"Explain Spring Boot"`|
|`.call()`|Sends the request to the model|—|
|`.content()`|Gets the generated text|—|

So your complete flow is:

```text
system() → How should AI behave?
       ↓
user()   → What does AI need to answer?
       ↓
call()   → Send it to LLM
       ↓
content() → Get the answer
```

One important point: **`system()` is not the same as a normal user prompt**. It is part of the chat message structure used by modern LLMs.

.
---

## 2️⃣ **DefaultChatClient** (Implementation)

### What It Is
The **concrete implementation** of the `ChatClient` interface. It handles the actual logic of building prompts, calling the model, and processing responses.

### Simplified Implementation
```java
public class DefaultChatClient implements ChatClient {
    private final ChatModel chatModel;
    private final String defaultSystem;
    private final ChatOptions defaultOptions;
    
    // Constructor
    public DefaultChatClient(ChatModel chatModel, String defaultSystem, ChatOptions defaultOptions) {
        this.chatModel = chatModel;
        this.defaultSystem = defaultSystem;
        this.defaultOptions = defaultOptions;
    }
    
    @Override
    public ChatResponse call(String userMessage) {
        // Build prompt with defaults
        var prompt = new Prompt(
            List.of(
                new SystemMessage(defaultSystem),
                new UserMessage(userMessage)
            ),
            defaultOptions
        );
        return chatModel.call(prompt);
    }
    
    @Override
    public ChatResponse call(Prompt prompt) {
        // Delegate directly to the model
        return chatModel.call(prompt);
    }
    
    @Override
    public Flux<ChatResponse> stream(Prompt prompt) {
        return chatModel.stream(prompt);
    }
    
    @Override
    public ChatClientRequestSpec prompt() {
        return new DefaultChatClientRequestSpec(this, chatModel);
    }
    
    // Static builder class
    public static class Builder implements ChatClient.Builder {
        private final ChatModel chatModel;
        private String defaultSystem;
        private ChatOptions defaultOptions;
        
        public Builder(ChatModel chatModel) {
            this.chatModel = chatModel;
        }
        
        @Override
        public Builder defaultSystem(String systemText) {
            this.defaultSystem = systemText;
            return this;
        }
        
        @Override
        public Builder defaultOptions(ChatOptions options) {
            this.defaultOptions = options;
            return this;
        }
        
        @Override
        public ChatClient build() {
            return new DefaultChatClient(chatModel, defaultSystem, defaultOptions);
        }
    }
}
```

---

## 3️⃣ **Builder Pattern** (ChatClient.Builder)

### What It Is
A **fluent builder** that creates `ChatClient` instances with custom defaults.

### How to Use
```java
@Service
public class ChatService {
    private final ChatClient chatClient;
    
    public ChatService(OpenAiChatModel openAiModel) {
        // 1. Build with defaults
        this.chatClient = ChatClient.builder(openAiModel)
            .defaultSystem("You are a helpful assistant")
            .defaultOptions(OpenAiChatOptions.builder()
                .withTemperature(0.7)
                .withModel("gpt-4")
                .build())
            .build();
    }
    
    public String chat(String message) {
        // Uses the defaults automatically
        return chatClient.call(message).getResult().getOutput().getContent();
    }
}
```

### Builder Methods Explained

| Method | Purpose | Example |
|--------|---------|---------|
| `defaultSystem()` | Set default system message | `.defaultSystem("You are a pirate")` |
| `defaultOptions()` | Set default model options | `.defaultOptions(OpenAiChatOptions.builder().withTemperature(0.9).build())` |
| `build()` | Create the ChatClient instance | `.build()` |

---

## 4️⃣ **Prompt** (Request Object)

### What It Is
The **request object** sent to the LLM. Contains messages and options.

### Structure
```java
public class Prompt {
    private final List<Message> messages;
    private final ChatOptions options;
    
    // Constructors
    public Prompt(String userMessage) {
        this(List.of(new UserMessage(userMessage)));
    }
    
    public Prompt(List<Message> messages) {
        this(messages, null);
    }
    
    public Prompt(List<Message> messages, ChatOptions options) {
        this.messages = messages;
        this.options = options;
    }
    
    // Getters
    public List<Message> getMessages() { return messages; }
    public ChatOptions getOptions() { return options; }
}
```

### Message Types
```java
// System Message (sets the behavior/persona)
SystemMessage system = new SystemMessage("You are a helpful assistant");

// User Message (the actual query)
UserMessage user = new UserMessage("What is Spring AI?");

// Assistant Message (previous response, for conversation)
AssistantMessage assistant = new AssistantMessage("Spring AI is a framework...");

// Multiple messages for conversation history
List<Message> conversation = List.of(
    new SystemMessage("You are a helpful assistant"),
    new UserMessage("What is Java?"),
    new AssistantMessage("Java is a programming language..."),
    new UserMessage("Tell me more about Spring")
);
```

### Creating a Prompt
```java
// Method 1: Simple string
Prompt prompt = new Prompt("Hello, how are you?");

// Method 2: With system message
Prompt prompt = new Prompt(List.of(
    new SystemMessage("You are a helpful assistant"),
    new UserMessage("What is Spring Boot?")
));

// Method 3: With options
Prompt prompt = new Prompt(
    List.of(new UserMessage("Tell me a joke")),
    OpenAiChatOptions.builder()
        .withTemperature(0.9)
        .withMaxTokens(100)
        .build()
);
```

---

## 5️⃣ **ChatResponse** (Response Object)

### What It Is
The **response object** returned from the LLM. Contains one or more generations (choices).

### Structure
```java
public class ChatResponse {
    private final List<Generation> generations;  // Multiple choices
    private final Map<String, Object> metadata;   // API metadata
    
    // Constructor
    public ChatResponse(List<Generation> generations) {
        this(generations, Map.of());
    }
    
    public ChatResponse(List<Generation> generations, Map<String, Object> metadata) {
        this.generations = generations;
        this.metadata = metadata;
    }
    
    // Helper methods
    public Generation getResult() {
        return generations.isEmpty() ? null : generations.get(0);
    }
    
    public String getContent() {
        return getResult() != null ? getResult().getOutput().getContent() : "";
    }
    
    // Getters
    public List<Generation> getGenerations() { return generations; }
    public Map<String, Object> getMetadata() { return metadata; }
}
```

### Generation Object
```java
public class Generation {
    private final AssistantMessage output;
    private final Map<String, Object> metadata;
    
    public Generation(AssistantMessage output) {
        this(output, Map.of());
    }
    
    public Generation(AssistantMessage output, Map<String, Object> metadata) {
        this.output = output;
        this.metadata = metadata;
    }
    
    public AssistantMessage getOutput() { return output; }
    public Map<String, Object> getMetadata() { return metadata; }
}
```

### Working with ChatResponse
```java
ChatResponse response = chatClient.call("Hello");

// Get primary response
String content = response.getResult().getOutput().getContent();
// Same as: response.getContent()

// Get all generations (if n > 1)
List<Generation> allGenerations = response.getGenerations();
for (Generation gen : allGenerations) {
    System.out.println(gen.getOutput().getContent());
    System.out.println("Finish reason: " + gen.getMetadata().get("finishReason"));
}

// Get metadata
Map<String, Object> metadata = response.getMetadata();
String id = (String) metadata.get("id");
String model = (String) metadata.get("model");
Integer usage = (Integer) metadata.get("usage");
```

---

## 6️⃣ **call() Method** (The Core Action)

### What It Does
Sends a prompt to the LLM and **waits synchronously** for the complete response.

### Call Chain Flow

```mermaid
sequenceDiagram
    participant App as Your Code
    participant Client as ChatClient
    participant Prompt as Prompt<br>(Request)
    participant Model as ChatModel
    participant LLM as OpenAI API
    participant Response as ChatResponse<br>(Response)
    
    App->>Client: call("Hello")
    Client->>Prompt: new Prompt("Hello")
    Prompt-->>Client: Prompt object
    Client->>Model: call(Prompt)
    Note over Model: Convert to API format
    Model->>LLM: HTTP POST /v1/chat/completions
    Note over LLM: Process request<br>(may take 1-3 seconds)
    LLM-->>Model: JSON Response
    Note over Model: Parse JSON
    Model-->>Client: ChatResponse
    Client-->>App: ChatResponse
```

### call() Method Variants

```java
// 1. Call with string (simplest)
ChatResponse response1 = chatClient.call("Hello");
String content1 = response1.getContent();

// 2. Call with Prompt object
Prompt prompt = new Prompt("Hello");
ChatResponse response2 = chatClient.call(prompt);

// 3. Call with system message
ChatResponse response3 = chatClient.prompt()
    .system("You are a helpful assistant")
    .user("What is Spring?")
    .call();

// 4. Call with options
ChatResponse response4 = chatClient.prompt()
    .user("Tell me a joke")
    .options(OpenAiChatOptions.builder()
        .withTemperature(0.9)
        .withMaxTokens(100)
        .build())
    .call();

// 5. Call with conversation history
ChatResponse response5 = chatClient.prompt()
    .messages(
        new SystemMessage("You are a helpful assistant"),
        new UserMessage("What is Java?"),
        new AssistantMessage("Java is a programming language..."),
        new UserMessage("Tell me more")
    )
    .call();
```

### call() vs stream()

| Feature | call() | stream() |
|---------|--------|----------|
| **Response** | Complete response at once | Tokens arrive one by one |
| **Return Type** | `ChatResponse` (blocking) | `Flux<ChatResponse>` (reactive) |
| **Time to first token** | Full processing time | ~100-300ms |
| **Use Case** | Simple interactions | Streaming UI, real-time |
| **Memory** | Stores full response | Processes incrementally |

```java
// Synchronous call
ChatResponse response = chatClient.call("Write a poem");
System.out.println(response.getContent());

// Streaming call
Flux<ChatResponse> stream = chatClient.stream("Write a poem");
stream.subscribe(token -> {
    System.out.print(token.getContent()); // Prints token by token
});
```

---

## 🔄 Complete Working Example

Here's a **full example** showing all components together:

```java
@Service
public class CompleteChatService {
    private final ChatClient chatClient;
    private final ChatModel chatModel;
    
    // 1. Setup with Builder
    public CompleteChatService(OpenAiChatModel openAiModel) {
        this.chatModel = openAiModel;
        
        this.chatClient = ChatClient.builder(openAiModel)
            .defaultSystem("You are a helpful Java expert")
            .defaultOptions(OpenAiChatOptions.builder()
                .withTemperature(0.7)
                .withModel("gpt-4")
                .build())
            .build();
    }
    
    // 2. Simple call
    public String simpleChat(String message) {
        ChatResponse response = chatClient.call(message);
        return response.getResult().getOutput().getContent();
    }
    
    // 3. Call with custom prompt
    public String customChat(String userMessage, String systemMessage) {
        Prompt prompt = new Prompt(
            List.of(
                new SystemMessage(systemMessage),
                new UserMessage(userMessage)
            ),
            OpenAiChatOptions.builder()
                .withTemperature(0.9)
                .withMaxTokens(500)
                .build()
        );
        
        ChatResponse response = chatClient.call(prompt);
        return response.getContent();
    }
    
    // 4. Fluent API call
    public String fluentChat(String message) {
        return chatClient.prompt()
            .system("You are a witty assistant")
            .user(message)
            .call()
            .content();  // Direct content extraction
    }
    
    // 5. Streaming
    public Flux<String> streamingChat(String message) {
        return chatClient.stream(message)
            .map(response -> response.getContent());
    }
    
    // 6. Multi-turn conversation
    public String conversationChat(String userMessage) {
        // Build conversation history
        List<Message> messages = List.of(
            new SystemMessage("You are a helpful assistant"),
            new UserMessage("What is Spring Boot?"),
            new AssistantMessage("Spring Boot is a framework that..."),
            new UserMessage(userMessage)
        );
        
        Prompt prompt = new Prompt(messages);
        ChatResponse response = chatClient.call(prompt);
        return response.getContent();
    }
    
    // 7. Direct low-level call (bypassing ChatClient)
    public String directModelCall(String message) {
        Prompt prompt = new Prompt(
            List.of(new UserMessage(message)),
            OpenAiChatOptions.builder()
                .withTemperature(0.8)
                .build()
        );
        
        ChatResponse response = chatModel.call(prompt);
        return response.getContent();
    }
}
```

---

## 📊 Component Relationship Summary

| Component | Role | Created By | Used By |
|-----------|------|------------|---------|
| **ChatClient** | Interface | Builder | Your App |
| **DefaultChatClient** | Implementation | Builder | ChatClient interface |
| **Builder** | Factory | `ChatClient.builder()` | Your App |
| **Prompt** | Request | Your App / Client | ChatModel |
| **ChatResponse** | Response | ChatModel | Your App |
| **Generation** | Individual choice | ChatModel | ChatResponse |
| **Message** | Content part | Your App | Prompt |
| **call()** | Method | ChatClient/ChatModel | Your App |
| **ChatModel** | Provider interface | Spring AI | ChatClient |

---

## 🎯 Best Practices

```java
// ✅ DO: Build client once, reuse everywhere
@Configuration
public class AiConfig {
    @Bean
    public ChatClient chatClient(OpenAiChatModel model) {
        return ChatClient.builder(model)
            .defaultSystem("You are a helpful assistant")
            .build();
    }
}

// ✅ DO: Use fluent API for readability
String response = chatClient.prompt()
    .user("Tell me a joke")
    .call()
    .content();

// ✅ DO: Handle streaming for long responses
Flux<String> stream = chatClient.stream(longPrompt)
    .map(ChatResponse::getContent);

// ❌ DON'T: Create new ChatClient for every request
public String badPractice() {
    ChatClient client = ChatClient.builder(chatModel).build();
    return client.call("Hello").getContent(); // Inefficient!
}

// ✅ DO: Reuse ChatClient
public String goodPractice() {
    return chatClient.call("Hello").getContent();
}

// ✅ DO: Use metadata for debugging
ChatResponse response = chatClient.call("Hello");
log.info("Response ID: {}", response.getMetadata().get("id"));
log.info("Tokens used: {}", response.getMetadata().get("usage"));
```

---

## 📝 Summary Table

| Concept | Type | Purpose |
|---------|------|---------|
| **ChatClient** | Interface | Main API for your app |
| **DefaultChatClient** | Class | Implementation of ChatClient |
| **Builder** | Inner Class | Creates ChatClient with defaults |
| **call()** | Method | Synchronous request to LLM |
| **stream()** | Method | Asynchronous streaming request |
| **Prompt** | Class | Request object (messages + options) |
| **ChatResponse** | Class | Response object (generations + metadata) |
| **Generation** | Class | Single choice from LLM |
| **Message** | Interface | Individual message (system/user/assistant) |
| **ChatModel** | Interface | Low-level provider abstraction |

Would you like me to explain any specific part in more detail or show more advanced usage (like function calling, tool integration, or vector stores)?
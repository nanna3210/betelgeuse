In Spring AI, **defaults** let you pre-configure a `ChatClient` once so every request inherits the same baseline behavior, keeping your runtime code clean and consistent.

### 🎯 What Are Defaults?

Defaults are settings applied at the **`ChatClient.Builder` level**. They act as a baseline for all requests made by that client instance. You can override them per-request, but if you don't, the defaults apply automatically.

### 📋 Main Default Methods

| Default Method | Purpose | Example |
| :--- | :--- | :--- |
| **`defaultSystem()`** | Sets a global system message (persona/constraints) for all requests | `builder.defaultSystem("You are a technical assistant.")` |
| **`defaultUser()`** | Sets a default user message template for all requests | `builder.defaultUser("Answer concisely.")` |
| **`defaultTools()`** | Registers tools (functions) available to every request | `builder.defaultTools(new MathTools())` |
| **`defaultOptions()`** | Sets model parameters like `temperature`, `model`, `maxTokens` | `builder.defaultOptions(ChatOptions.builder().temperature(0.3).build())` |
| **`defaultAdvisors()`** | Registers `Advisor` interceptors for all requests | `builder.defaultAdvisors(new MemoryAdvisor())` |

### 💻 Practical Example

Here is how you typically configure a `ChatClient` with defaults in a Spring `@Configuration` class:

```java
@Configuration
public class ChatConfig {

    @Bean
    public ChatClient chatClient(ChatClient.Builder builder) {
        return builder
            .defaultSystem("""
                You are a helpful Java coding assistant.
                Always provide code examples in Markdown format.
                Keep answers under 300 words.
                """)
            .defaultOptions(ChatOptions.builder()
                .temperature(0.3)      // Lower randomness
                .maxTokens(500)        // Limit response length
                .build())
            .build();
    }
}
```

Then in your service, you can use it without repeating the configuration:

```java
String response = chatClient.prompt()
    .user("How do I use Optional in Java?")
    .call()
    .content();
```

The system message and options from the defaults are automatically included in every call.

### 📊 Defaults vs. Per-Request Overrides

Defaults are **not absolute**—you can override them at the request level when needed. The precedence order is:

**Per-request > ChatClient Builder defaults > Auto-configuration properties**

| Level | Set Via | Scope |
| :--- | :--- | :--- |
| **Auto-configuration** | `application.properties` (e.g., `spring.ai.openai.chat.options.temperature=0.7`) | All models/requests in the app |
| **ChatClient Builder** | `builder.defaultOptions(...)` | All requests from that specific client |
| **Per-request** | `chatClient.prompt().options(...)` | Single request only |

For example, you can override the default temperature for one specific request:

```java
String creativeResponse = chatClient.prompt()
    .user("Write a poem about Spring Boot.")
    .options(ChatOptions.builder().temperature(1.0).build())  // Overrides the 0.3 default
    .call()
    .content();
```

### ⚠️ Important Caveats

**System messages in defaults are not a security mechanism.** As noted earlier, they only bias the model—they don't guarantee behavior. Sensitive logic should be in your application code.

**Advisor configurations may ignore ChatClient defaults in some versions.** There have been reported issues where `RetrievalAugmentationAdvisor`'s internal `ChatClient` ignores builder-level options like temperature and uses only the global properties instead. If you rely on advisors heavily, verify the actual behavior in your Spring AI version.

**Tool defaults are registered once.** When using `.defaultTools()`, the tools are bound to the `ChatClient` instance. If you need different tools for different requests, use `.tools()` at the prompt level instead, which replaces the defaults for that call.

### 🔄 When to Use Defaults

Use defaults when you want **consistency across all requests** from a client—for example, a dedicated "customer support bot" client that always has the same persona and tone. Use per-request overrides when you need **one-off variations** within that same client, like a single creative writing request from the support bot.

# Spring AI — Defaults

Defaults are settings applied at the `ChatClient.Builder` level. They act as a baseline for all requests made by that client instance.

If a request doesn't specify its own settings, the defaults are applied automatically.

## 1. Example

Java

```
ChatClient chatClient = ChatClient.builder(chatModel)
        .defaultSystem("You are an expert Java developer.")
        .defaultUser("Explain the concept with examples.")
        .build();
```

Here, the defaults are configured once when creating the `ChatClient`.

Every request made using this client can inherit those defaults.

## 2. How defaults work

ChatClient.Builder

Configure defaults once

`defaultSystem(...)`

`defaultUser(...)`

`defaultOptions(...)`

Build ChatClient

The client retains the configured defaults.

Request A

No override

Uses defaults

Request B

Overrides options

Uses overrides

## 3. Default vs request-specific settings

### Default settings

Java

```
ChatClient chatClient = ChatClient.builder(chatModel)
        .defaultSystem("You are a Java expert.")
        .defaultOptions(
                OpenAiChatOptions.builder()
                        .temperature(0.7)
                        .build()
        )
        .build();
```

### Request 1 — use defaults

Java

```
String response = chatClient.prompt()
        .user("Explain Kafka")
        .call()
        .content();
```

The request inherits the default system instruction and temperature.

### Request 2 — override temperature

Java

```
String response = chatClient.prompt()
        .user("Explain Kafka")
        .options(
                OpenAiChatOptions.builder()
                        .temperature(0.2)
                        .build()
        )
        .call()
        .content();
```

Here, the request uses the request-specific temperature rather than the default temperature, subject to the option-merging behavior of the Spring AI version and provider.

## 4. Common default methods

|  
Method

|

Purpose

|  
| --- | --- |  
|

`defaultSystem()`

|

Default system instructions

|  
|

`defaultUser()`

|

Default user text

|  
|

`defaultOptions()`

|

Default model options

|  
|

`defaultAdvisors()`

|

Default advisors

|  
|

`defaultAdvisors(...)`

|

Default advisor configuration

|  
|

`defaultToolNames()`

|

Default tool names

|  
|

`defaultTools()`

|

Default tool callbacks

|

The available overloads vary by Spring AI version.

## Interview answer

"Defaults in Spring AI are configurations applied at the `ChatClient.Builder` level. They establish a baseline for requests made through that client instance. Individual requests can override those settings when necessary, allowing common instructions, model options, and advisors to be configured once and reused."

Key takeaway: Configure common behavior once at the builder level; customize individual prompts only when needed.
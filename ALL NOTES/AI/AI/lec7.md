---
notion_page_id: 3f5db6aa-17a8-81a4-80bc-ce0c8b1d2a7b
---
To externalize `ChatClient` configuration into a reusable bean, you create a `@Configuration` class that defines a `ChatClient` bean using the auto-configured `ChatClient.Builder`. This keeps your runtime code focused on user input, while all the default behaviors are set up once during application startup.

### 🎯 Why Externalize to a Bean?

The core idea is **separation of design-time configuration from runtime execution** . By defining defaults (like system messages, model options, or advisors) when the bean is created, your controllers and services stay clean—they only need to supply the user's message.

### 💻 Basic ChatClient Bean Example

Here's a straightforward example of creating a `ChatClient` bean with a default system message:

```java
@Configuration
public class ChatClientConfig {

    @Bean
    public ChatClient chatClient(ChatClient.Builder builder) {
        return builder
            .defaultSystem("You are a friendly chat bot that answers questions in the voice of a pirate.")
            .build();
    }
}
```

In this setup, Spring automatically injects the `ChatClient.Builder`, which you use to configure and build the final `ChatClient` .

### 📝 Using the Bean in Your Code

Once defined, you can inject this configured `ChatClient` anywhere in your application:

```java
@RestController
class AIController {

    private final ChatClient chatClient;

    // The configured ChatClient is injected directly
    AIController(ChatClient chatClient) {
        this.chatClient = chatClient;
    }

    @GetMapping("/ai/simple")
    public Map<String, String> completion(@RequestParam(defaultValue = "Tell me a joke") String message) {
        return Map.of("completion",
            this.chatClient.prompt()
                .user(message) // Only the user message is needed here
                .call()
                .content());
    }
}
```

The system message is already baked into the `chatClient`, so the controller method only deals with the runtime user input .

### 🔧 Advanced Configuration Options

You can configure much more than just the system message at the builder level. Here are the primary defaults you can set :

| Default Method | Purpose |
| :--- | :--- |
| **`defaultSystem()`** | Sets the global system message (persona/instructions). |
| **`defaultUser()`** | Sets a default user message template. |
| **`defaultOptions()`** | Sets model parameters like `temperature`, `maxTokens`, or `model`. |
| **`defaultTools()`** / **`defaultFunctions()`** | Registers tools (functions) available to the AI. |
| **`defaultAdvisors()`** | Adds advisors for tasks like memory or logging. |

### ⚠️ Important Considerations

- **Multiple Models**: If your application uses more than one chat model, the auto-configured `ChatClient.Builder` might have ambiguity issues. In that case, you can inject a specific `ChatModel` (qualified by name) and build the `ChatClient` manually .
- **Advisor Behavior**: There have been reported issues where advisors configured on the builder may not persist correctly across multiple calls in some versions. If you rely heavily on advisors, test their behavior .

### 🔄 When to Use Bean Externalization

Use this pattern when you need a **consistently configured client** for a specific purpose—like a customer support bot with a fixed persona, or a code assistant with low temperature. For one-off variations within that same purpose, you can still override defaults at the request level (e.g., `chatClient.prompt().options(...)`).
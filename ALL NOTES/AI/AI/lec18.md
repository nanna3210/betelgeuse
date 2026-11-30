# Spring AI: Understanding Auto-configured `ChatMemory`

Spring AI can automatically configure a `ChatMemory` bean so you don't have to create the memory infrastructure manually.

Let's break down your code and understand what happens behind the scenes.

## 1. What does Spring AI auto-configure?

By default, Spring AI uses two components for basic chat memory:

|  
Component

|

Responsibility

|  
| --- | --- |  
|

`InMemoryChatMemoryRepository`

|

Stores conversation messages in memory.

|  
|

`MessageWindowChatMemory`

|

Manages which messages are retained in the conversation history.

|

Think of them as two different responsibilities:

- Repository: Where the messages are stored.
    
- ChatMemory: How the conversation history is managed.
    

`MessageWindowChatMemory` uses the repository to store and retrieve messages while managing the message window.

## 2. How the components work together

Your application

Spring Boot

`ChatClient`

Receives the user's question

`MessageChatMemoryAdvisor`

Retrieves conversation history and adds it to the request

`MessageWindowChatMemory`

Manages the messages included in the conversation window

`InMemoryChatMemoryRepository`

Stores messages in application memory

After the advisor retrieves the history, the ChatClient sends the conversation context to the LLM. The resulting exchange can then be stored for subsequent requests.

## 3. Understanding your `@Bean` code

Here is the cleaned-up version of your code:

Java

```
@Bean
ChatClient chatClient(
        ChatClient.Builder builder,
        ChatMemory chatMemory) {

    return builder
            .defaultAdvisors(
                MessageChatMemoryAdvisor.builder(chatMemory)
                    .build()
            )
            .build();
}
```

Let's understand it line by line.

### `@Bean`

Java

```
@Bean
```

Tells Spring to register the returned object in the application context.

Spring manages the `ChatClient` bean, so other Spring-managed components can inject it.

### `ChatClient.Builder builder`

Java

```
ChatClient.Builder builder
```

Spring provides the configured builder, which you use to create a `ChatClient`.

It can already have configuration from your Spring AI setup, such as the chat model.

### `ChatMemory chatMemory`

Java

```
ChatMemory chatMemory
```

Spring injects the auto-configured `ChatMemory` bean.

You don't need to manually instantiate `InMemoryChatMemoryRepository` or `MessageWindowChatMemory` for the default auto-configuration.

### `MessageChatMemoryAdvisor.builder(chatMemory)`

Java

```
MessageChatMemoryAdvisor.builder(chatMemory)
    .build()
```

Creates an advisor that uses the injected memory to retrieve and reuse conversation messages.

### `.defaultAdvisors(...)`

Java

```
.defaultAdvisors(
    MessageChatMemoryAdvisor.builder(chatMemory).build()
)
```

Registers the advisor as a default for requests made through this `ChatClient`.

So, when you use this client, the memory advisor participates automatically.

## 4. Practical example

Imagine a Spring Boot chatbot.

First request:

Java

```
chatClient.prompt()
    .user("My name is Nav.")
    .call()
    .content();
```

The AI responds:

```
Nice to meet you, Nav!
```

Second request:

Java

```
chatClient.prompt()
    .user("What is my name?")
    .call()
    .content();
```

If both requests use the same conversation ID, the advisor can retrieve the previous messages and provide them to the LLM.

The AI can then respond:

```
Your name is Nav.
```

### Important: Conversation ID

To associate requests with the same conversation, pass a consistent conversation ID through the advisor's context.

For example:

Java

```
chatClient.prompt()
    .user("What is my name?")
    .advisors(a -> a.param(
        ChatMemory.CONVERSATION_ID,
        "user-123"
    ))
    .call()
    .content();
```

Use the same ID for subsequent requests belonging to that conversation. Without a consistent ID, the advisor may not retrieve the intended conversation history.

## 5. What does “in-memory” mean?

The default `InMemoryChatMemoryRepository` stores messages in the application's memory.

That means:

- Messages are available while the application retains them.
    
- Restarting the application generally loses this in-memory conversation history.
    
- Multiple application instances do not automatically share the same in-memory messages.
    

For a production application requiring persistent memory, you can configure a persistent repository or another storage approach supported by your Spring AI version.

## 6. Complete picture

## Remember this for interviews

Spring AI's default chat memory setup

1. Spring Boot auto-configures a `ChatMemory` bean.
    
2. `InMemoryChatMemoryRepository` stores the messages.
    
3. `MessageWindowChatMemory` manages the conversation history window.
    
4. `MessageChatMemoryAdvisor` retrieves and injects relevant chat history into ChatClient requests.
    
5. A consistent conversation ID connects multiple requests to the same conversation.
    

Interview answer: Spring AI auto-configures chat memory using an in-memory repository and a message-window implementation. We can inject the `ChatMemory` bean into a `ChatClient` and register a `MessageChatMemoryAdvisor` as a default advisor. This allows the client to retrieve and reuse conversation history across requests, provided they share the same conversation ID. The default in-memory storage is not durable across application restarts.
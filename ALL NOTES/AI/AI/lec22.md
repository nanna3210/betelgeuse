# Limit Chat History in Spring AI

When using `MessageChatMemoryAdvisor`, you usually don't want to send the entire conversation history to the LLM on every request.

For example, after 100 messages, sending everything can increase token usage, latency, and cost.

Spring AI provides `MessageWindowChatMemory` to manage a limited window of conversation messages.

## 1. Configure a maximum history size

You can configure the maximum number of messages retained in the chat memory window.

Java

```
@Bean
ChatMemory chatMemory() {
    return MessageWindowChatMemory.builder()
        .maxMessages(10)
        .build();
}
```

Here, `maxMessages(10)` sets the memory window to 10 messages.

## 2. How the window works

Suppose the conversation contains:

|  
Message

|

Content

|  
| --- | --- |  
|

1

|

User: Hi

|  
|

2

|

AI: Hello!

|  
|

3

|

User: My name is Nav

|  
|

4

|

AI: Nice to meet you

|  
|

5

|

User: I am a Java developer

|  
|

6

|

AI: Great!

|  
|

7

|

User: Explain Kafka

|  
|

8

|

AI: Kafka is...

|

If the configured window is 4 messages, the memory retains the most recent messages in the window.

Chat history window

4 messages

Older messages removed from the window

User: Hi

AI: Hello!

Messages retained

User: I am a Java developer

AI: Great!

User: Explain Kafka

AI: Kafka is...

The advisor uses the available memory window when preparing subsequent requests.

## 3. Complete ChatClient configuration

Java

```
@Configuration
public class ChatConfig {

    @Bean
    ChatMemory chatMemory() {
        return MessageWindowChatMemory.builder()
            .maxMessages(10)
            .build();
    }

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
}
```

Now your `ChatClient` uses a memory window limited to 10 messages.

## 4. Important distinction

Limiting memory is not the same as limiting tokens.

- `maxMessages(10)` limits the number of messages in the memory window.
    
- Ten long messages could still consume many tokens.
    
- Older messages outside the window are no longer available through that window, unless you store or retrieve them separately.
    

For long-running conversations, you can combine a recent message window with summaries or vector-based retrieval to preserve useful older information.
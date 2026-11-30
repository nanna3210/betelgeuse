# `MessageChatMemoryAdvisor` in Spring AI

`MessageChatMemoryAdvisor` is a built-in Spring AI advisor that allows your `ChatClient` to remember previous messages in a conversation.

It retrieves chat history from a `ChatMemory` implementation, adds that history to the current LLM request, and helps maintain continuity across multiple interactions.

## 1. Why do we need it?

By default, an LLM doesn't automatically remember what you asked in a previous, separate API request.

For example:

Request 1:

```
User: My name is Nav.
AI: Nice to meet you, Nav!
```

Request 2:

```
User: What is my name?
```

Without conversation history, the model might not know your name.

With `MessageChatMemoryAdvisor`, Spring AI can retrieve the previous exchange and include it in the second request.

The AI receives context similar to:

```
User: My name is Nav.
Assistant: Nice to meet you, Nav!
User: What is my name?
```

Now it can answer:

```
Your name is Nav.
```

## 2. How it works internally

1. User sends a message

“What is my name?”

2. MessageChatMemoryAdvisor

Reads the conversation ID from the advisor context

3. ChatMemory

Retrieves existing messages for that conversation

4. Add chat history

Previous messages + current user message

5. LLM generates response

The new exchange can be saved to memory

## 3. Code example

### Configure the `ChatClient`

Java

```
@Configuration
public class ChatConfig {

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

What's happening?

- Spring injects the configured `ChatMemory` bean.
    
- `MessageChatMemoryAdvisor.builder(chatMemory)` creates the advisor.
    
- `defaultAdvisors()` registers it for requests made through this client.
    
- The advisor retrieves and reuses conversation history.
    

### Send messages with a conversation ID

Java

```
String answer = chatClient.prompt()
    .user("My name is Nav")
    .advisors(a -> a.param(
        ChatMemory.CONVERSATION_ID,
        "chat-101"
    ))
    .call()
    .content();
```

Next request:

Java

```
String answer = chatClient.prompt()
    .user("What is my name?")
    .advisors(a -> a.param(
        ChatMemory.CONVERSATION_ID,
        "chat-101"
    ))
    .call()
    .content();
```

The same `"chat-101"` ID lets the advisor retrieve the previous conversation.

## 4. What happens behind the scenes?

Conceptually, the advisor performs these operations:

Java

```
String conversationId = getConversationIdFromContext();

// 1. Retrieve existing messages
List<Message> history =
    chatMemory.get(conversationId);

// 2. Add history to the current model request
// (The advisor does this internally)

// 3. Send request to the LLM
// (ChatClient handles the model call)

// 4. Save the new user/assistant exchange
// (The advisor manages memory updates)
```

This is conceptual pseudocode, not the actual source implementation. The advisor handles the integration with the ChatClient request lifecycle.

## 5. How does it differ from `PromptChatMemoryAdvisor`?

|  
Feature

|

MessageChatMemoryAdvisor

|

PromptChatMemoryAdvisor

|  
| --- | --- | --- |  
|

History format

|

Structured messages

|

Plain-text history

|  
|

Integration

|

Adds messages to model context

|

Adds history to prompt text

|  
|

Conversation ID

|

Used to retrieve history

|

Used to retrieve history

|

## 6. Important interview points

1. It is a Spring AI `Advisor` for conversational memory.
    
2. It uses `ChatMemory` rather than directly managing database storage itself.
    
3. It relies on a conversation ID to identify which history to retrieve.
    
4. It can be registered as a default advisor on `ChatClient`.
    
5. It does not give the LLM permanent memory by itself. The persistence and lifetime of memory depend on the configured repository.
    

In one sentence: `MessageChatMemoryAdvisor` connects `ChatClient` with `ChatMemory`, retrieves previous messages for a conversation ID, and supplies them as structured conversation context so the LLM can respond coherently across multiple requests.
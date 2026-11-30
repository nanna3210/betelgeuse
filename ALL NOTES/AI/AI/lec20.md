# How Spring AI Maintains `conversationId` Behind the Scenes

The most important thing to understand is:

Spring AI does not automatically know which user conversation a new HTTP request belongs to. Your application must provide a consistent conversation ID, or configure a mechanism to obtain one.

Spring AI then uses that ID as a key to associate messages with the correct conversation.

Let's follow what happens internally in a Spring Boot application.

## 1. The big picture

Imagine your Angular frontend sends messages to a Spring Boot backend, which uses Spring AI's `ChatClient`.

Angular frontend

Keeps track of the active conversation ID

Spring Boot REST Controller

Receives message + conversation ID

ChatClient + Memory Advisor

Uses the ID to retrieve and update chat history

ChatMemoryRepository

Stores messages under that conversation ID

The conversation ID is the link connecting multiple requests to the same chat history.

## 2. Who creates the conversation ID?

Usually, your application creates it when a new conversation starts.

For example, the frontend could generate a UUID:

JavaScript

```
const conversationId = crypto.randomUUID();
```

Example:

```
conversationId = "chat-abc-123"
```

The frontend keeps that ID and sends it with every message in the same conversation.

Spring AI uses it to retrieve the correct messages.

## 3. Step-by-step: First conversation

Suppose a user opens your chatbot.

### Step 1: Start a new conversation

Your backend creates a conversation ID:

Java

```
String conversationId = UUID.randomUUID().toString();
```

For example:

```
chat-abc-123
```

Your application returns this ID to the frontend.

### Step 2: User sends the first message

JSON

```
{
  "conversationId": "chat-abc-123",
  "message": "My name is Nav"
}
```

### Step 3: Backend passes the ID to the advisor

Java

```
chatClient.prompt()
    .user("My name is Nav")
    .advisors(a -> a.param(
        ChatMemory.CONVERSATION_ID,
        "chat-abc-123"
    ))
    .call()
    .content();
```

The advisor uses `chat-abc-123` to identify the conversation.

### Step 4: Memory stores the exchange

Conceptually, the repository associates messages with the ID:

|  
Conversation ID

|

Message

|  
| --- | --- |  
|

`chat-abc-123`

|

User: My name is Nav

|  
|

`chat-abc-123`

|

Assistant: Nice to meet you, Nav!

|

The actual repository stores message objects, not necessarily this exact table structure.

## 4. What happens on the second request?

The user asks:

JSON

```
{
  "conversationId": "chat-abc-123",
  "message": "What is my name?"
}
```

The backend again passes the same ID to the advisor.

The advisor retrieves the conversation history and adds it to the model's context.

Second request

“What is my name?”

chat-abc-123

Memory lookup

Find messages for chat-abc-123

Retrieved history

User: My name is Nav.

Assistant: Nice to meet you, Nav!

LLM answers

“Your name is Nav.”

The advisor can then save the new exchange under the same conversation ID.

## 5. Complete Spring Boot example

Here's a simplified implementation showing how the ID flows through the application.

### REST Controller

Java

```
@RestController
@RequestMapping("/chat")
public class ChatController {

    private final ChatClient chatClient;

    public ChatController(ChatClient chatClient) {
        this.chatClient = chatClient;
    }

    @PostMapping
    public String chat(@RequestBody ChatRequest request) {

        return chatClient.prompt()
            .user(request.message())
            .advisors(a -> a.param(
                ChatMemory.CONVERSATION_ID,
                request.conversationId()
            ))
            .call()
            .content();
    }
}
```

### Request DTO

Java

```
public record ChatRequest(
    String conversationId,
    String message
) {}
```

### ChatClient configuration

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

The `ChatClient` bean is reusable. Each request supplies its own conversation ID.

## 6. Does Spring AI automatically maintain the ID?

Here's the key distinction:

|  
Responsibility

|

Who handles it?

|  
| --- | --- |  
|

Generate a new conversation ID

|

Your application

|  
|

Keep track of the active conversation

|

Usually your frontend or backend

|  
|

Pass the ID to the advisor

|

Your application

|  
|

Retrieve messages by ID

|

Chat memory implementation

|  
|

Store messages associated with the ID

|

Chat memory implementation/repository

|  
|

Limit retained messages

|

`MessageWindowChatMemory`

|

The default `InMemoryChatMemoryRepository` stores conversations in memory, but it doesn't automatically associate a logged-in user with a conversation.

Also, a conversation ID is not authentication. Your backend should verify that the requesting user is authorized to access that conversation.

## 7. One last thing: What if the application restarts?

With the default in-memory repository:

- The conversation ID may still exist in your frontend.
    
- But the messages stored in application memory may be lost after a restart.
    
- Sending the same ID won't restore messages that no longer exist.
    

For persistent conversations, use a persistent storage implementation and manage conversation ownership appropriately.

Interview takeaway: Spring AI uses the conversation ID as a key for retrieving and storing chat history. The application supplies a consistent ID for each conversation, and the memory advisor uses that ID to load prior messages and save the new exchange.
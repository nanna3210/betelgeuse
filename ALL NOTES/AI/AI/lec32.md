---
notion_page_id: 3f5db6aa-17a8-810c-bb31-cd0d00b7459f
---
In **Spring AI**, `ChatClient` provides a fluent API for building a chat request.

### `chatClient.prompt().user(...)`

The simplest way to think about it is:

```java
chatClient
    .prompt()
    .user("What is Spring Boot?")
    .call()
    .content();
```

The flow is:

```text
ChatClient
    │
    ▼
.prompt()
    │
    │ creates/configures a new prompt request
    ▼
.user("What is Spring Boot?")
    │
    │ adds the USER message
    ▼
.call()
    │
    │ sends request to the ChatModel/LLM
    ▼
.content()
    │
    ▼
String response
```

### What does `.prompt()` do?

```java
chatClient.prompt()
```

It **starts building a new chat request**.

It doesn't send anything to the LLM yet.

Think of it as:

> "I want to create a request to the AI."

---

### What does `.user()` do?

```java
.user("Explain dependency injection")
```

It adds a message with the **USER role** to the prompt.

Conceptually, you're creating:

```text
messages = [
    {
        role: USER,
        content: "Explain dependency injection"
    }
]
```

Then:

```java
.call()
```

actually sends that request to the model.

---

## Example

```java
String response = chatClient
        .prompt()
        .user("Explain Kafka in simple terms")
        .call()
        .content();
```

Behind the scenes, conceptually:

```text
.prompt()
   ↓
Create Prompt Request
   ↓
.user("Explain Kafka...")
   ↓
Add UserMessage
   ↓
.call()
   ↓
ChatModel
   ↓
LLM
   ↓
AI Response
   ↓
.content()
   ↓
String
```

### Why not just do this?

You can also use:

```java
chatClient
    .prompt("Explain Kafka")
    .call()
    .content();
```

This is essentially a **shortcut** for supplying the user prompt.

So:

```java
chatClient.prompt("Explain Kafka")
```

is roughly equivalent to:

```java
chatClient
    .prompt()
    .user("Explain Kafka")
```

The second form becomes much more useful when you want to configure the request:

```java
chatClient
    .prompt()
    .system("You are an expert Java developer.")
    .user("Explain Kafka")
    .call()
    .content();
```

Now you have:

```text
SYSTEM
"You are an expert Java developer."

        +

USER
"Explain Kafka"
```

The important distinction is:

|Method|Purpose|
|---|---|
|`.prompt()`|Start building a request|
|`.system()`|Add/configure system instructions|
|`.user()`|Add the user's message|
|`.call()`|Execute the request|
|`.content()`|Extract the AI's text response|

So when you see:

```java
chatClient.prompt().user(...)
```

read it mentally as:

> **"Start a new chat request and add this text as the user's message."**
# Making Spring AI `ChatClient` “Remember” with Advisors

In Spring AI, a `ChatClient` is normally stateless between separate requests. If you want it to remember previous conversations, you can use Chat Memory Advisors.

There are different ways to provide conversational context, depending on whether you need recent messages, token-efficient history, or long-term semantic memory.

## 1. The three approaches

MessageChatMemoryAdvisor

Recent conversation history

Retrieves chat messages from a `ChatMemory` implementation and adds them to the conversation as messages.

Use when: You want a chatbot to remember what was said earlier in the same conversation.

PromptChatMemoryAdvisor

History inside the prompt

Adds conversation history as text in the user prompt rather than as separate chat messages.

Use when: You want to provide history in a prompt-oriented format.

VectorStoreChatMemoryAdvisor

Semantic memory

Uses a vector store to retrieve relevant past conversation content based on semantic similarity.

Use when: You need to find relevant information from a large conversation history.

## 2. How vector-based chat memory works

Imagine you are building a Spring Boot AI assistant.

On Monday, you tell it:

> I am a Java developer working with Spring Boot, Kafka, and Angular.

On Tuesday, you ask:

> What kind of project should I build next?

The AI can retrieve the earlier information even if you don't repeat your technical background in the new question.

## Semantic memory flow

User asks a question

“What project should I build next?”

Create query embedding

Convert the question into a numerical vector representing its meaning.

Search vector database

Find relevant stored messages using semantic similarity.

Add retrieved context

Include relevant memories in the prompt sent to the model.

LLM generates response

Suggests a project using the retrieved information.

Important: A vector database doesn't magically remember everything. It retrieves stored information that is relevant to the current query. The result depends on what was stored, embedding quality, and retrieval settings.

## 3. Example: VectorStoreChatMemoryAdvisor

A simplified Spring AI example:

Java

```java
ChatClient chatClient = ChatClient.builder(chatModel)
    .defaultAdvisors(
        VectorStoreChatMemoryAdvisor.builder(vectorStore)
            .build()
    )
    .build();
```

Then use the client:

Java

```java
String response = chatClient.prompt()
    .user("What project should I build next?")
    .call()
    .content();
```

The advisor can retrieve relevant stored conversation information and add it to the model's context.

This is an illustrative setup. Exact builder methods and required configuration depend on your Spring AI version.

## 4. When to use which?

|  
Requirement

|

Advisor

|  
| --- | --- |  
|

Remember recent messages in a conversation

|

`MessageChatMemoryAdvisor`

|  
|

Insert chat history as text in the prompt

|

`PromptChatMemoryAdvisor`

|  
|

Retrieve relevant past messages semantically

|

`VectorStoreChatMemoryAdvisor`

|

## 5. Interview-ready explanation

> Spring AI provides different memory advisors to make a ChatClient conversational. MessageChatMemoryAdvisor adds chat history as structured messages, while PromptChatMemoryAdvisor includes the history as text in the prompt. VectorStoreChatMemoryAdvisor uses vector search and embeddings to retrieve semantically relevant past messages. It is useful for long-running or knowledge-based conversations where retrieving relevant information is more practical than sending the entire chat history every time.

One key distinction: Vector-based memory is not the same as sending the complete conversation history. It is a retrieval-based approach, so it can find relevant information from older messages without necessarily including every message in the prompt.
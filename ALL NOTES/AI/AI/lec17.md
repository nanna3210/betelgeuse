# Spring AI: Making `ChatClient` Remember with Advisors

Spring AI Advisors allow a `ChatClient` to reuse conversation history across multiple interactions.

Your notes describe two built-in advisors. The important difference is how the previous conversation is added to the LLM request.

## 1. `MessageChatMemoryAdvisor`

Structured messages

Stores conversation history as a sequence of chat messages and adds those messages to the model's context.

For example, the conversation might be:

```
User: My name is Nav.
AI: Nice to meet you, Nav.

User: What is my name?
AI: Your name is Nav.
```

The advisor can provide the earlier user and assistant messages when processing the next question.

### How it works

Previous conversation

User and AI messages

ChatMemory

Stores structured messages

MessageChatMemoryAdvisor

Retrieves and adds history

LLM receives chat context

Previous messages + current question

Use it when: You want the model to see the actual conversation history as chat messages.

Note: It adds the available/retrieved history according to the memory configuration; it does not necessarily send the entire conversation indefinitely.

## 2. `PromptChatMemoryAdvisor`

Plain-text history

This advisor takes conversation history and inserts it into the prompt as text, rather than providing it as separate structured chat messages.

Example:

```
System:
You are a helpful assistant.

Previous conversation:
User: My name is Nav.
AI: Nice to meet you, Nav.

Current question:
What is my name?
```

The model receives the history as part of the prompt and can use it to answer.

Use it when: You want conversation history represented as text in a prompt-oriented format.

### Important version note

Your note says `PromptChatMemoryAdvisor` was removed in Spring AI 2.0. That is a version-specific API detail; check the documentation for the exact Spring AI version you're using before relying on it.

## 3. Compare them

|  
Feature

|

MessageChatMemoryAdvisor

|

PromptChatMemoryAdvisor

|  
| --- | --- | --- |  
|

Memory representation

|

Structured chat messages

|

Plain text

|  
|

How history is included

|

As messages in model context

|

As text in the prompt

|  
|

Typical use

|

Conversational chat

|

Prompt-oriented history

|  
|

Main distinction

|

Preserves message structure

|

Formats history as text

|

## Easy way to remember

- Message = “Here are the actual messages we exchanged.”
    
- Prompt = “Here is a text representation of our previous conversation.”
    

Both approaches provide context to the LLM. Neither guarantees unlimited memory: the amount of history included depends on the memory implementation and configuration.
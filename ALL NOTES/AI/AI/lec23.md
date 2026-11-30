---
notion_page_id: 3f5db6aa-17a8-8115-8cd3-dd34fd5a7b51
---
In Spring AI, **`CallAdvisor`** is an interface used to intercept, modify, and extend **synchronous (non-streaming)** LLM requests and responses.

  

Think of it as an **HTTP Filter or Spring AOP Aspect, but specifically designed for AI Model calls**. It allows you to run cross-cutting logic _before_ a prompt reaches the LLM and _after_ the LLM returns a response.

  

## How it Fits into Spring AI Architecture

Whenever you invoke `chatClient.prompt().call()`, Spring AI passes the request through an **Advisor Chain**. Each `CallAdvisor` in the chain gets a chance to:

  

1. Inspect or modify the `ChatClientRequest` (e.g., inject chat history, rephrase prompts, add system instructions).
    
      
    
2. Delegate to the next advisor in the chain using `callAdvisorChain.nextCall(...)`.
    
      
    
3. Inspect or modify the returned `ChatClientResponse` (e.g., log token usage, audit output, or validate JSON schemas).
    
      
    

_(Note: For reactive/streaming LLM calls using `.stream()`, Spring AI uses `StreamAdvisor` instead)._

  

## The Interface Definition

Java

```java
public interface CallAdvisor extends Advisor {
    ChatClientResponse adviseCall(ChatClientRequest chatClientRequest, CallAdvisorChain callAdvisorChain);
}
```

## What is it Used For?

### 1. Built-in Spring AI Advisors

Spring AI ships with several built-in `CallAdvisor` implementations:

  

- **`MessageChatMemoryAdvisor`**: Automatically loads past conversation history from memory into the prompt before calling the model, and saves the new AI response after completion.
    
      
    
- **`SimpleLoggerAdvisor`**: Logs outgoing prompts and incoming LLM responses for debugging.
    
      
    
- **`TokenUsageAuditAdvisor`**: Tracks and records token consumption for monitoring costs.
    
      
    
- **`RetrievalAugmentationAdvisor`**: Fetches relevant context from a Vector Database or Web Search Retriever and injects it into the prompt (RAG).
    
      
    

### 2. Creating a Custom `CallAdvisor`

You can implement `CallAdvisor` to write custom logic. For example, a custom advisor that adds system guardrails or logs prompt execution time:

Java

```java
import org.springframework.ai.chat.client.ChatClientRequest;
import org.springframework.ai.chat.client.ChatClientResponse;
import org.springframework.ai.chat.client.advisor.api.CallAdvisor;
import org.springframework.ai.chat.client.advisor.api.CallAdvisorChain;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class CustomTimingAdvisor implements CallAdvisor {

    private static final Logger log = LoggerFactory.getLogger(CustomTimingAdvisor.class);

    @Override
    public ChatClientResponse adviseCall(ChatClientRequest request, CallAdvisorChain chain) {
        long startTime = System.currentTimeMillis();
        
        // 1. BEFORE CALL: Intercept and log input
        log.info("Sending prompt to LLM: {}", request.prompt().getContents());

        // 2. EXECUTE NEXT IN CHAIN: Delegate to downstream advisors / model call
        ChatClientResponse response = chain.nextCall(request);

        // 3. AFTER CALL: Intercept response and calculate execution duration
        long duration = System.currentTimeMillis() - startTime;
        log.info("LLM responded in {} ms", duration);

        return response;
    }

    @Override
    public String getName() {
        return "CustomTimingAdvisor";
    }

    @Override
    public int getOrder() {
        return 0; // Order in the advisor chain
    }
}
```
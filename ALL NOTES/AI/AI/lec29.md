---
notion_page_id: 3f5db6aa-17a8-8187-aa23-f51cf567a6e9
---
Here is a complete, production-ready Spring Boot setup demonstrating **Semantic Caching** using Redis, `JedisPooled` (or Redis client), `EmbeddingModel`, `SemanticCache`, `SemanticCacheAdvisor`, and `ChatClient`.

  

### 1. `application.properties`

Properties

```
# Spring AI Model Configurations
spring.ai.openai.api-key=${OPENAI_API_KEY}
spring.ai.openai.chat.options.model=gpt-4o-mini
spring.ai.openai.embedding.options.model=text-embedding-3-small

# Redis Connection Properties
spring.data.redis.host=localhost
spring.data.redis.port=6379

# Semantic Cache Settings
spring.ai.advisor.semantic-cache.redis.host=localhost
spring.ai.advisor.semantic-cache.redis.port=6379
spring.ai.advisor.semantic-cache.time-to-live=1h
```

### 2. Spring Configuration (`RedisSemanticCacheConfig.java`)

This class defines all required beans: `JedisPooled` (Redis Client), `EmbeddingModel`, `SemanticCache`, `SemanticCacheAdvisor`, and `ChatClient`.

  

Java

```
package com.example.demo.config;

import com.redis.jedis.JedisPooled;
import org.springframework.ai.chat.cache.semantic.RedisSemanticCache;
import org.springframework.ai.chat.cache.semantic.SemanticCache;
import org.springframework.ai.chat.cache.semantic.SemanticCacheAdvisor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RedisSemanticCacheConfig {

    @Value("${spring.data.redis.host:localhost}")
    private String redisHost;

    @Value("${spring.data.redis.port:6379}")
    private int redisPort;

    // 1. Bean of Redis Client (JedisPooled used by Spring AI Redis components)
    @Bean
    public JedisPooled jedisPooled() {
        return new JedisPooled(redisHost, redisPort);
    }

    // 2. Bean of SemanticCache backed by Redis Vector Search
    @Bean
    public SemanticCache semanticCache(JedisPooled jedisPooled, EmbeddingModel embeddingModel) {
        return RedisSemanticCache.builder()
                .jedis(jedisPooled)
                .embeddingModel(embeddingModel)
                .indexName("spring-ai-semantic-cache-idx")
                .prefix("cache:")
                .distanceThreshold(0.15) // Cosine similarity distance (lower = stricter match)
                .build();
    }

    // 3. Bean of SemanticCacheAdvisor
    @Bean
    public SemanticCacheAdvisor semanticCacheAdvisor(SemanticCache semanticCache) {
        return new SemanticCacheAdvisor(semanticCache); // Intercepts prompts & checks Redis
    }

    // 4. Bean of ChatClient configured with the SemanticCacheAdvisor
    @Bean
    public ChatClient chatClient(ChatModel chatModel, SemanticCacheAdvisor semanticCacheAdvisor) {
        return ChatClient.builder(chatModel)
                .defaultAdvisors(semanticCacheAdvisor) // Attach advisor globally to ChatClient
                .build();
    }
}
```

> **Note on `EmbeddingModel`:** When using `spring-ai-openai-spring-boot-starter` or `spring-ai-ollama-spring-boot-starter`, Spring Boot automatically creates and injects the `EmbeddingModel` bean into the context based on your `application.properties`.
> 
>   

### 3. REST Controller (`ChatController.java`)

Java

```
package com.example.demo.controller;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
public class ChatController {

    private final ChatClient chatClient;

    public ChatController(ChatClient chatClient) {
        this.chatClient = chatClient;
    }

    @GetMapping("/api/chat")
    public Map<String, Object> chat(@RequestParam String prompt) {
        long startTime = System.currentTimeMillis();

        // ChatClient executes query through SemanticCacheAdvisor
        String response = chatClient.prompt()
                .user(prompt)
                .call()
                .content();

        long duration = System.currentTimeMillis() - startTime;

        Map<String, Object> result = new HashMap<>();
        result.put("prompt", prompt);
        result.put("response", response);
        result.put("executionTimeMs", duration);

        return result;
    }
}
```

### 4. Interactive Demo

Assume Redis and your Spring Boot application are running.

  

#### **Request 1: First Initial Call (Cache Miss)**

Bash

```
curl "http://localhost:8080/api/chat?prompt=What%20is%20the%20capital%20of%20France?"
```

- **Output:**
    
      
    
    JSON
    
    ```
    {
      "prompt": "What is the capital of France?",
      "response": "The capital of France is Paris.",
      "executionTimeMs": 1120
    }
    ```
    
- **What Happened:** The prompt was converted into a vector embedding, searched in Redis (miss), sent to OpenAI/LLM (took ~1.1s), and stored in Redis with its embedding.
    
      
    

#### **Request 2: Semantically Equivalent Call (Cache Hit)**

Bash

```
curl "http://localhost:8080/api/chat?prompt=Tell%20me%20France's%20capital%20city"
```

- **Output:**
    
      
    
    JSON
    
    ```
    {
      "prompt": "Tell me France's capital city",
      "response": "The capital of France is Paris.",
      "executionTimeMs": 24
    }
    ```
    
- **What Happened:** The phrasing changed, but the semantic vector distance fell within the distance threshold in Redis. `SemanticCacheAdvisor` bypassed the LLM completely and returned the cached response in **24ms**.
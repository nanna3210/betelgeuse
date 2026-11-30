---
notion_page_id: 3f5db6aa-17a8-8192-b47a-cff57ac32e0d
---
# Spring Boot & AI Integration Guide: Google ADK, Spring AI & RAG Pipeline Architecture

This comprehensive reference manual synthesizes the concepts covered in this technical session—ranging from agent orchestration with **Google Agent Development Kit (ADK)** to robust **Spring AI RAG pipelines** and production-grade **Document Post-Processors**.

  

## 1. Google Agent Development Kit (ADK) Overview

Google’s **Agent Development Kit (ADK)** is an open-source framework designed to build, test, evaluate, and deploy autonomous, production-ready agentic workflows.

  

### Core Architectural Pillars

- **Agents:** Goal-driven reasoning engines that execute tasks based on model prompts and structured system directives.
    
      
    
- **Tools:** Callable functions, REST endpoints, and enterprise services that enable agents to interact with external databases and applications.
    
      
    
- **Session Services:** State-management abstraction layers handling long-term context, short-term conversational history, and memory persistence.
    
      
    
- **Orchestration Primitives:** Native support for multi-agent interaction styles, including sequential pipelines, dynamic routing, and specialist hierarchies.
    
      
    

## 2. In-Process Integration: Spring Boot & Google ADK

By embedding Google ADK into a Spring Boot ecosystem, you bridge the gap between generative AI capabilities and enterprise Java backend infrastructure.

  

### Execution Sequence

**1.1. Add Dependencies:**Maven / Gradle.

Add the ADK Spring Boot Starter alongside the core Gemini SDK to your build manifest:

  

XML

```
<dependency>
    <groupId>com.google.adk</groupId>
    <artifactId>adk-spring-boot-starter</artifactId>
    <version>0.1.0</version>
</dependency>
<dependency>
    <groupId>com.google.genai</groupId>
    <artifactId>google-genai</artifactId>
    <version>0.1.0</version>
</dependency>
```

**2.2. Configure API & Session Settings:**application.yml.

Define credentials and persistence configurations:

  

YAML

```
google:
  adk:
    api-key: ${GOOGLE_API_KEY}
    model: gemini-2.5-flash
    session-store: redis
```

**3.3. Expose Business Services as Tools:**@AdkTool Annotation.

Annotate Spring-managed service methods. JavaDoc descriptions and `@AdkTool` metadata guide the LLM on tool usage:

  

Java

```
package com.example.demo.service;

import com.google.adk.annotation.AdkTool;
import org.springframework.stereotype.Service;

@Service
public class OrderService {

    @AdkTool(description = "Retrieves real-time order delivery status from the database using an order ID.")
    public String getOrderStatus(String orderId) {
        return "Order " + orderId + " is IN_TRANSIT. Delivery estimated in 2 days.";
    }
}
```

**4.4. Register Agent Bean:**@Configuration.

Assemble your agent by binding business service beans to its execution context:

  

Java

```
package com.example.demo.config;

import com.google.adk.Agent;
import com.example.demo.service.OrderService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class AgentConfig {

    @Bean
    public Agent customerSupportAgent(OrderService orderService) {
        return Agent.builder()
            .name("CustomerSupportAgent")
            .instruction("Assist users with order tracking inquiries.")
            .addToolFromBean(orderService)
            .build();
    }
}
```

## 3. Configuration Management: Safe Binding in Spring Boot

To manage sensitive keys (such as Tavily search API credentials or Gemini keys) without leaking secrets or breaking unit tests, prefer **Type-Safe Configuration Properties Records** over `System.getenv()`.

  

### Modern Configuration Pattern (Spring Boot 3+)

#### 1. Configuration Record Definition

Java

```
package com.example.openai.helper;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.util.Assert;

@ConfigurationProperties(prefix = "tavily")
public record TavilyProperties(
    String apiKey,
    String baseUrl,
    int resultLimit
) {
    public TavilyProperties {
        Assert.hasText(apiKey, "Tavily API Key must be supplied via configuration files or TAVILY_API_KEY env variable.");
        if (baseUrl == null || baseUrl.isBlank()) {
            baseUrl = "https://api.tavily.com/search";
        }
        if (resultLimit <= 0) {
            resultLimit = 5;
        }
    }
}
```

#### 2. Registering Property Beans

Avoid `NoSuchBeanDefinitionException` during Spring application context initialization by enabling configuration properties scan on your `@Configuration` or `@SpringBootApplication` class:

  

Java

```java
package com.example.openai.config;

import com.example.openai.helper.TavilyProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@EnableConfigurationProperties(TavilyProperties.class) // Instantiates and registers TavilyProperties in ApplicationContext
public class WebSearchRAGChatClientConfig {
    // Bean definitions...
}
```

## 4. Understanding Advisors & Interception Mechanics

When calling `chatClient.prompt().advisors(a -> a.param(...)).call()`, global advisors (such as `RetrievalAugmentationAdvisor`) can execute even if they are not explicitly declared inside the individual request method.

  

### Advisor Invocation Lifecycle

```
[ HTTP Controller Endpoint ]
          │
          ▼
   chatClient.prompt()
          │
          ├──> Appends Request Parameters: param(CONVERSATION_ID, "user_123")
          │
          ▼
[ ChatClient Interceptor Chain ]
          │
          ├───► 1. MessageChatMemoryAdvisor (Reads CONVERSATION_ID -> Injects History)
          ├───► 2. RetrievalAugmentationAdvisor (Executes Query Transformation & Retrieval)
          ├───► 3. PIIMaskingDocumentPostProcessor (Sanitizes Context Chunks)
          │
          ▼
[ LLM Gateway / Inference API ]
```

### Global vs. Request-Scope Advisor Binding

|**Approach**|**Configuration Mechanics**|**Use Case**|
|---|---|---|
|**Global (`defaultAdvisors`)**|Set on `ChatClient.Builder.defaultAdvisors(...)` during bean creation.|Standard application behavior where every chat invocation requires memory or RAG augmentation.|
|**Request-Scoped (`.advisors()`)**|Configured dynamically per endpoint call inside the controller method.|Granular control where specific endpoints require custom pipeline behavior (e.g., standard chat vs. document chat).|

## 5. Advanced Post-Retrieval Sanitization: PII Masking

Post-retrieval processing allows you to intercept retrieved vector context before it is formatted into the prompt sent to the LLM.

  

### Production PII Masking Implementation

Java

```java
package com.example.openai.rag.postprocessor;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.ai.document.Document;
import org.springframework.ai.rag.Query;
import org.springframework.ai.rag.postretrieval.document.DocumentPostProcessor;
import org.springframework.util.Assert;
import org.springframework.util.CollectionUtils;

import java.util.List;
import java.util.regex.Pattern;

public class PIIMaskingDocumentPostProcessor implements DocumentPostProcessor {

    private static final Logger logger = LoggerFactory.getLogger(PIIMaskingDocumentPostProcessor.class);

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "\\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}\\b",
            Pattern.CASE_INSENSITIVE);
    private static final Pattern PHONE_PATTERN = Pattern.compile(
            "\\b(\\+?\\d{1,3}[-.\\s]?)?\\(?\\d{3}\\)?[-.\\s]?\\d{3}[-.\\s]?\\d{4}\\b",
            Pattern.CASE_INSENSITIVE);

    private final String emailReplacement;
    private final String phoneReplacement;

    // Private constructor enforcing instantiation through the Builder
    private PIIMaskingDocumentPostProcessor(Builder builder) {
        this.emailReplacement = builder.emailReplacement;
        this.phoneReplacement = builder.phoneReplacement;
    }

    public static Builder builder() {
        return new Builder();
    }

    @Override
    public List<Document> process(Query query, List<Document> documents) {
        Assert.notNull(query, "query cannot be null");
        Assert.notNull(documents, "documents cannot be null");
        Assert.noNullElements(documents, "documents list cannot contain null elements");

        if (CollectionUtils.isEmpty(documents)) {
            return documents;
        }

        logger.debug("Executing PII sanitization pass for query: {}", query.text());

        return documents.stream()
                .map(doc -> {
                    String rawText = doc.getText() != null ? doc.getText() : "";
                    String sanitizedText = maskPII(rawText);
                    
                    // Documents in Spring AI are immutable. Use .mutate() to create sanitized clones.
                    return doc.mutate()
                            .text(sanitizedText)
                            .metadata("pii_masked", true)
                            .build();
                })
                .toList();
    }

    private String maskPII(String text) {
        String masked = EMAIL_PATTERN.matcher(text).replaceAll(emailReplacement);
        return PHONE_PATTERN.matcher(masked).replaceAll(phoneReplacement);
    }

    // Static Inner Builder Class
    public static class Builder {
        private String emailReplacement = "[REDACTED_EMAIL]";
        private String phoneReplacement = "[REDACTED_PHONE]";

        public Builder emailReplacement(String emailReplacement) {
            this.emailReplacement = emailReplacement;
            return this;
        }

        public Builder phoneReplacement(String phoneReplacement) {
            this.phoneReplacement = phoneReplacement;
            return this;
        }

        public PIIMaskingDocumentPostProcessor build() {
            return new PIIMaskingDocumentPostProcessor(this);
        }
    }
}
```

## 6. Architecture & Implementation Best Practices

### 1. Immutability Principles in Spring AI

Spring AI `Document` instances are immutable by design to prevent side-effect bugs across asynchronous pipeline execution steps. Always use the `.mutate()` builder method when altering text or appending metadata tags:

  

Java

```
doc.mutate()
   .text(modifiedContent)
   .metadata("processed_by", "PIIPostProcessor")
   .build();
```

### 2. Standardizing Design Patterns

When creating custom pipeline components:

  

- Avoid fake factory methods that return the concrete class instead of a dedicated `Builder`.
    
      
    
- Provide a true inner `Builder` class with default property settings to enable fluent, chainable configuration that aligns naturally with standard Spring AI extensions.
    
      
    

### 3. Fail-Fast Assertions

Incorporate defensive checks (`Assert.notNull`, `Assert.hasText`) at method boundaries to surface configuration errors early during system bootstrap rather than at runtime during production user queries.
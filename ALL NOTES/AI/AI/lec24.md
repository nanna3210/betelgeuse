---
notion_page_id: 3f5db6aa-17a8-8160-88de-f3181d182de7
---
In Spring AI's modular Retrieval-Augmented Generation (RAG) architecture, **`QueryTransformer`** components clean, rewrite, or restructure raw user queries **before** they hit your document retriever (Vector Store, Web Search API, or Database).

  

Raw user input is often messy, ambiguous, or contains chat context that yields poor vector similarity searches. `queryTransformers` resolve this **pre-retrieval phase**.

  

## Why Use Query Transformers?

If a user asks: _"Can you tell me more about that?"_

  

- **Without Query Transformer:** The retriever searches for "Can you tell me more about that?", returning useless documents.
    
      
    
- **With Query Transformer (`RewriteQueryTransformer`):** The transformer inspects past chat history and converts the query into: _"What is the policy for employee parental leave in India?"_, resulting in accurate vector matches.
    
      
    

## Built-In Spring AI Implementations

Spring AI provides several built-in query transformer classes in `org.springframework.ai.rag.preretrieval.query.transformation`:

  

### 1. `RewriteQueryTransformer`

Uses an LLM to rephrase and refine ambiguous or context-dependent queries into standalone search queries using past chat history.

  

### 2. `CompressionQueryTransformer`

Uses an LLM to condense long-winded user prompts, removing conversational fluff and isolating the core intent for better keyword and embedding lookup.

  

### 3. `TranslationQueryTransformer`

Translates user queries from foreign languages into the primary language used by your underlying Vector Store or Search Engine before running the query.

  

## How it Fits in `RetrievalAugmentationAdvisor`

You pass one or a chain of `queryTransformers` to your `RetrievalAugmentationAdvisor`:

Java

```java
@Bean
public Advisor webSearchRAGAdvisor(
        RestClient.Builder restClientBuilder,
        TavilyProperties tavilyProperties,
        ChatClient.Builder chatClientBuilder) {

    // 1. Define a QueryTransformer to rewrite incoming user prompts
    QueryTransformer rewriteTransformer = RewriteQueryTransformer.builder()
            .chatClientBuilder(chatClientBuilder)
            .build();

    // 2. Define your DocumentRetriever
    WebSearchDocumentRetriever retriever = WebSearchDocumentRetriever.builder()
            .restClientBuilder(restClientBuilder)
            .properties(tavilyProperties)
            .build();

    // 3. Attach queryTransformers to the RAG Advisor
    return RetrievalAugmentationAdvisor.builder()
            .queryTransformers(List.of(rewriteTransformer)) // Executed BEFORE document retrieval
            .documentRetriever(retriever)
            .build();
}
```

## Pre-Retrieval Flow Summary

```text
Raw User Prompt ("tell me more about that")
                  │
                  ▼
   ┌──────────────────────────────┐
   │    queryTransformers         │ ───> Rewrites query using LLM context
   └──────────────────────────────┘
                  │
                  ▼
      Transformed Query ("Explain Company Health Insurance Policy")
                  │
                  ▼
   ┌──────────────────────────────┐
   │      DocumentRetriever       │ ───> Executes Web Search or Vector Search
   └──────────────────────────────┘
```
---
notion_page_id: 3f5db6aa-17a8-8137-914a-c4d1b509dc92
---
**Semantic Caching** is an optimization technique designed specifically for Large Language Model (LLM) applications. Unlike traditional key-value caching (which requires an exact input string match), semantic caching understands the **intent and meaning** of a prompt to serve cached responses.

  

If a user asks a question that is _conceptually similar_ to a previous query, the application returns the saved response instantly without invoking the LLM.

  

## The Problem with Traditional Caching for LLMs

Standard caches (like Redis using string keys) fail in LLM applications due to natural language variability:

  

```
User A: "How do I reset my password?"
User B: "I forgot my password, how can I change it?"
```

To a traditional cache, these are two completely distinct keys (`"How do I reset my password?"` $\neq$ `"I forgot my password..."`), leading to a **cache miss**. The application sends both prompts to the LLM, incurring duplicate costs and execution latency.

  

## How Semantic Caching Works

Semantic caching relies on **Embedding Models** and **Vector Databases** to measure semantic similarity rather than string equality.

  

```
Incoming User Query
       │
       ▼
[ Convert Query to Vector Embedding ]
       │
       ▼
[ Vector Similarity Search in Cache ]
       │
       ├───► Similarity Score ≥ Threshold (e.g., 0.92) ---> [ CACHE HIT ]  ---> Return Saved LLM Response
       │
       └───► Similarity Score < Threshold          ---> [ CACHE MISS ] ---> Call LLM ---> Cache Result & Return
```

1. **Vectorization:** When a prompt arrives, an embedding model converts it into a floating-point vector representing its semantic meaning.
    
      
    
2. **Similarity Search:** The cache checks its index using mathematical metrics like **Cosine Similarity**.
    
      
    
3. **Threshold Check:** If the distance to a previously cached prompt exceeds a defined confidence score (e.g., $0.90$ or higher), it triggers a **Cache Hit**.
    
      
    
4. **LLM Bypass:** On a hit, the system immediately returns the stored output. On a miss, it routes the query to the LLM, saves the prompt vector and response pair into the cache, and returns the response.
    
      
    

## Key Benefits

|**Metric**|**Without Semantic Cache**|**With Semantic Cache**|
|---|---|---|
|**Response Latency**|1,000 ms – 4,000+ ms (LLM API call)|10 ms – 50 ms (Local vector lookup)|
|**API Costs**|Paid on every input/output token|$0 for cached queries|
|**Rate Limits**|Hits LLM provider quotas rapidly|Reduces total outbound API throughput|

## Implementation in Spring AI & Java Ecosystems

In Java and Spring Boot applications, semantic caching is typically implemented using **RedisVL** (Redis Vector Library), **PgVector**, or specialized AI caching frameworks like **GPTCache**.

  

### Example Conceptual Architecture (Spring AI Component)

Java

```
@Component
public class SemanticCacheService {

    private final EmbeddingModel embeddingModel;
    private final VectorStore cacheVectorStore;
    private static final double SIMILARITY_THRESHOLD = 0.90;

    public SemanticCacheService(EmbeddingModel embeddingModel, VectorStore cacheVectorStore) {
        this.embeddingModel = embeddingModel;
        this.cacheVectorStore = cacheVectorStore;
    }

    public Optional<String> getCachedResponse(String userPrompt) {
        // Search vector cache for similar past prompts
        SearchRequest searchRequest = SearchRequest.builder()
                .query(userPrompt)
                .topK(1)
                .similarityThreshold(SIMILARITY_THRESHOLD)
                .build();

        List<Document> results = cacheVectorStore.similaritySearch(searchRequest);

        if (!results.isEmpty()) {
            // Cache Hit: Return stored LLM answer saved in metadata
            return Optional.ofNullable((String) results.get(0).getMetadata().get("llm_response"));
        }

        return Optional.empty(); // Cache Miss
    }

    public void put(String userPrompt, String llmResponse) {
        Document cacheEntry = Document.builder()
                .text(userPrompt)
                .metadata("llm_response", llmResponse)
                .build();

        cacheVectorStore.accept(List.of(cacheEntry));
    }
}
```

## Important Trade-offs & Challenges

- **Distance Threshold Tuning:** Setting the similarity threshold too high causes excessive cache misses. Setting it too low causes **hallucinated context hits** (returning answers to questions the user didn't actually ask).
    
      
    
- **Dynamic & Personalized Data:** Queries requiring real-time context (e.g., _"What is my current account balance?"_) must **bypass** semantic caching or include partition tags (like `user_id`) in the metadata filter.
    
      
    
- **Embedding Model Overhead:** Generating the query vector itself takes time (~20–50 ms), though this remains dramatically faster than waiting for LLM generation.
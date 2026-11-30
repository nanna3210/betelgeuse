---
notion_page_id: 3f5db6aa-17a8-8117-833b-ea8caa39eafc
---
In **Spring AI**, embedding models are abstracted through the `EmbeddingModel` interface. Spring AI acts as a unified adapter, allowing you to switch between different model providers (like OpenAI, Ollama, Azure OpenAI, or Hugging Face) using simple configuration changes rather than refactoring your code.

  

### Core Architecture in Spring AI

Spring AI provides a clean model-agnostic contract for generating vector embeddings:

  

Java

```
public interface EmbeddingModel extends Model {
    
    // Convert a simple string into a vector float array
    default float[] embed(String text);

    // Convert a Spring AI Document into a vector float array
    float[] embed(Document document);

    // Batch process multiple strings
    default List<float[]> embed(List<String> texts);

    // Full response execution returning metadata
    EmbeddingResponse call(EmbeddingRequest request);
}
```

### How It Works Under the Hood

When working with Spring AI, the embedding model operates across **two distinct phases** within a RAG pipeline:

  

#### Phase 1: Ingestion Time (Writing to Vector Store)

1. **Document Loading & Chunking:** Spring AI loads raw data (PDFs, text files, DB rows) and splits it into `Document` objects using a `DocumentTransformer` (e.g., `TokenTextSplitter`).
    
      
    
2. **Embedding Generation:** Spring AI automatically passes each text chunk to the configured `EmbeddingModel` (e.g., calling `embeddingModel.embed(document)`).
    
      
    
3. **Database Insertion:** The returned `float[]` array, along with the raw text and metadata, is written to your `VectorStore` (e.g., PgVector, Pinecone, Qdrant).
    
      
    

#### Phase 2: Query Time (Retrieval Augmented Generation)

1. **User Prompt Capture:** The user sends a question like _"How do I request time off?"_.
    
      
    
2. **Prompt Embedding:** The `VectorStore` internally invokes `embeddingModel.embed("How do I request time off?")` to generate a query vector.
    
      
    
3. **Similarity Search:** The database runs an **Approximate Nearest Neighbor (ANN)** search to find vectors closest in numerical distance to the query vector.
    
      
    
4. **Context Injection:** The matching text chunks are injected into the LLM system prompt as context.
    
      
    

### Code Example: Injecting and Using `EmbeddingModel`

#### 1. Add Configuration (`application.yml`)

When you include a starter dependency (e.g., `spring-ai-openai-spring-boot-starter` or `spring-ai-ollama-spring-boot-starter`), Spring Boot autoconfigures the `EmbeddingModel` bean.

  

YAML

```
spring:
  ai:
    openai:
      api-key: ${OPENAI_API_KEY}
      embedding:
        options:
          model: text-embedding-3-small # Selected embedding model
```

#### 2. Using `EmbeddingModel` Directly

You can inject `EmbeddingModel` anywhere in your application to convert text directly into numerical vectors:

  

Java

```
package com.example.ai.controller;

import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class EmbeddingController {

    private final EmbeddingModel embeddingModel;

    @Autowired
    public EmbeddingController(EmbeddingModel embeddingModel) {
        this.embeddingModel = embeddingModel;
    }

    @PostMapping("/api/embed")
    public float[] generateEmbedding(@RequestBody String text) {
        // Converts the text string into a float array vector (e.g., length 1536)
        return embeddingModel.embed(text);
    }
}
```

#### 3. Automatic Integration with `VectorStore`

In most applications, you rarely call `embeddingModel.embed()` directly. Instead, you inject `VectorStore`, which handles the embedding model call behind the scenes:

  

Java

```
@Service
public class IngestionService {

    private final VectorStore vectorStore; // EmbeddingModel is automatically injected inside VectorStore

    public IngestionService(VectorStore vectorStore) {
        this.vectorStore = vectorStore;
    }

    public void storeDocuments(List<Document> documents) {
        // VectorStore calls EmbeddingModel under the hood to generate vectors for each document
        vectorStore.accept(documents);
    }

    public List<Document> searchKnowledgeBase(String userQuery) {
        // VectorStore calls EmbeddingModel to convert userQuery into a vector, then executes similarity search
        return vectorStore.similaritySearch(userQuery);
    }
}
```

To watch a practical demonstration on how embedding models and vector databases work together, check out this [Spring AI Vector Embeddings Tutorial](https://www.youtube.com/watch?v=oCP57VQXOJg&utm_source=gemini). It walks through setting up an embedding model and performing similarity searches step-by-step.
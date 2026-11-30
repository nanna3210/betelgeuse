---
notion_page_id: 3f5db6aa-17a8-8168-bdfa-da376381b385
---
**Prompt Stuffing** is a technique where you inject external data directly into the prompt sent to the LLM. The idea is simple: since the model doesn't know your private data or recent information, you "stuff" that information into the prompt so the model can answer based on it.

### 🎯 Core Concept

LLMs are limited by their training data — they can't answer questions about private documents, recent events, or internal business data. Prompt Stuffing solves this by:

**Attaching relevant context data alongside the user's question, and sending both to the model.**

### 📊 How It Works

```mermaid
flowchart LR
    A[User asks a question] --> B[Retrieve relevant data]
    B --> C[Inject data into Prompt]
    C --> D[Send to LLM]
    D --> E[Generate answer based on context]

    style A fill:#bbdefb,stroke:#0d47a1,color:#000
    style B fill:#fff9c4,stroke:#f9a825,color:#000
    style C fill:#e1bee7,stroke:#6a1b9a,color:#000
    style E fill:#c8e6c9,stroke:#1b5e20,color:#000
```

### 💻 Spring AI Code Example

This example shows how to "stuff" a Wikipedia article about the 2022 Winter Olympics curling event into the prompt, so the model can answer a question that falls outside its training data.

**1. Template file (`qa-prompt.st`)**

```text
Answer the question based on the context below.

Context:
{context}

Question:
{question}
```

**2. Controller implementation**

```java
@GetMapping("/ai/stuff")
public String completion(
        @RequestParam(value = "message", defaultValue = "Which athletes won the gold medal in curling at the 2022 Winter Olympics?") String message,
        @RequestParam(value = "stuffit", defaultValue = "false") boolean stuffit) {

    PromptTemplate promptTemplate = new PromptTemplate(qaPromptResource);

    Map<String, Object> map = new HashMap<>();
    map.put("question", message);

    if (stuffit) {
        // Inject external document content as context
        map.put("context", docsToStuffResource);
    } else {
        map.put("context", "");
    }

    Prompt prompt = promptTemplate.create(map);
    return aiClient.generate(prompt).getGeneration().getText();
}
```

**3. Actual behavior comparison**

| Request | Model's Answer |
| :--- | :--- |
| `GET /ai/stuff` (no stuffing) | "I can't predict future events. My knowledge ends at September 2021." |
| `GET /ai/stuff?stuffit=true` (with stuffing) | "The gold medalists are — Men: Canada's Brad Gushue et al; Women: Great Britain's Eve Muirhead et al; Mixed doubles: Italy's Stefania Constantini and Amos Mosaner." |

### 🔗 Relationship to RAG

Prompt Stuffing is **the final step of the RAG (Retrieval-Augmented Generation) pipeline**. The full RAG flow is:

1. **Retrieve**: Find relevant document chunks from a vector database
2. **Stuff**: Merge those chunks into the prompt (this is Prompt Stuffing)
3. **Generate**: Send the stuffed prompt to the model

### ⚠️ Important Caveats

**Token limits are the core constraint.** You can't stuff all your data into the prompt — the model's context window has a size limit. So **filtering and selecting the most relevant data** is key to successful Prompt Stuffing.

**Template delimiter conflicts.** Spring AI uses `{}` as template variable placeholders by default. If your prompt also contains JSON content, the braces will conflict. You can use custom delimiters like `<` and `>` to avoid this.

**Best for simple scenarios.** Prompt Stuffing works well when the data volume is small and relevance filtering is straightforward. For large datasets or complex retrieval needs, a full RAG solution (vector database + similarity search) is more appropriate.
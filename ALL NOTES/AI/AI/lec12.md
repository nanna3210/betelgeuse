---
notion_page_id: 3f5db6aa-17a8-81a3-ade4-d16bce30f440
---
**ChatOptions controls the "personality" and "constraints" of model generation.** It is a unified configuration interface in Spring AI, abstracting common parameters for controlling model output behavior.

**The core parameters are as follows:**

| Parameter | Meaning | Effect |
| :--- | :--- | :--- |
| **Model** | The specific model to use | Specifies which model to use for this request (e.g., gpt-4o, claude-3-5-sonnet) |
| **Temperature** | Temperature | Controls randomness. 0 is the most deterministic, 1.0+ is the most creative |
| **Top P** | Nucleus sampling | Only considers tokens whose cumulative probability reaches P. More dynamic than Top K |
| **Top K** | Top-K sampling | Only considers the top K most likely tokens. "Cuts off" low-probability words |
| **Max Tokens** | Maximum tokens | Limits the length of generated content |
| **Frequency Penalty** | Frequency penalty | Reduces the model's tendency to repeat the same words. Higher values = less repetition |
| **Presence Penalty** | Presence penalty | Encourages the model to explore new topics. Higher values = more topics |
| **Stop Sequences** | Stop sequences | When the model generates any of these strings, it immediately stops |

### 🔧 Configuration Methods

**Global configuration (application.properties):**
```properties
spring.ai.openai.chat.options.model=gpt-4o
spring.ai.openai.chat.options.temperature=0.7
spring.ai.openai.chat.options.top-p=1.0
spring.ai.openai.chat.options.max-tokens=500
spring.ai.openai.chat.options.frequency-penalty=0.5
spring.ai.openai.chat.options.presence-penalty=0.3
```

**Per-request configuration (recommended):**
```java
// Creative scenario
chatClient.prompt()
    .user("Write a poem")
    .options(OpenAiChatOptions.builder()
        .temperature(0.9)      // High creativity
        .topP(0.9)             // Diverse vocabulary
        .maxTokens(500)        // Length limit
        .build())
    .call()
    .content();

// Precise scenario
chatClient.prompt()
    .user("Extract data from this JSON")
    .options(OpenAiChatOptions.builder()
        .temperature(0.1)      // Low randomness
        .frequencyPenalty(0.5) // Prevent repetition
        .build())
    .call()
    .content();
```

### 💡 Practical Recommendations

**Choose based on use case:** Creative writing uses Temperature 0.8-1.0; data extraction/JSON output uses Temperature 0; balanced Q&A uses 0.7.

**Don't adjust both Temperature and Top P simultaneously:** Most AI vendors recommend adjusting only one to avoid conflicting behaviors.

**Frequency Penalty vs Presence Penalty:** Use Frequency Penalty when the model keeps repeating specific words; use Presence Penalty when the model keeps circling back to the same concept.

**Support varies by model:** OpenAI supports Temperature, Top P, Max Tokens, Frequency/Presence Penalty; Ollama supports Top K, Frequency/Presence Penalty, and many model-specific parameters (such as numCtx, numGPU, repeatPenalty).
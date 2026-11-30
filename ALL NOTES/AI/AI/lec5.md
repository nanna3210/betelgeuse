---
notion_page_id: 3f5db6aa-17a8-81a6-8b88-d6904f60f846
---
```java
  
@RestController  
@RequestMapping("/api")  
public class ChatController {  
    private final ChatClient chatClient;  
    public ChatController ( ChatClient chatClient ) {  
       this.chatClient = chatClient;  
    }  
    @GetMapping("/chat")  
    public String  getMessage(@RequestParam ("message") String message  ){  
       String response = chatClient.prompt()  
             .system("""  
        You are a legal assistant. You only answer questions related to law.        If someone asks about anything else, politely reply:        "Sorry, I can only answer legal questions."        Always respond in clear, professional language.        Keep your answers under 500 words.        """)  
             .user(message)  
             .call()  
             .content();  
       return response;  
    }  
    @GetMapping("/ollama/chat")  
    public  String  getOllamChat(@RequestParam ("message") String message) {  
       return this.chatClient.prompt ( message ).call ().content ();  
    }  
}
```

In Spring AI, the **SystemMessage** acts as a set of high-level instructions that define the AI's **persona, constraints, and behavioral rules**. Think of it as the "job description" or "operating manual" you give the model before it ever sees the user's question.

### 🎯 How SystemMessage Constrains the AI

The system message works by establishing a context that influences every response the model generates. It doesn't "hard-code" behavior—LLMs are probabilistic—but it strongly biases the model toward a specific role and output style.

A well-crafted system message typically includes several key elements:

| Element | Purpose | Example |
| :--- | :--- | :--- |
| **Role Definition** | Tells the AI who it is | "You are a legal assistant" |
| **Capability Boundaries** | Defines what it should/shouldn't answer | "Only answer legal questions" |
| **Output Format** | Specifies how to structure responses | "Return answers in Markdown" |
| **Length Control** | Sets expectations for response size | "Keep answers under 300 words" |
| **Tone/Style** | Defines the voice and approach | "Use plain, accessible language" |

### 💻 Practical Example

Here's a concrete example of a system message that constrains an AI to act as a **legal assistant**:

```java
String response = chatClient.prompt()
    .system("""
        You are a legal assistant. You only answer questions related to law.
        If someone asks about anything else, politely reply:
        "Sorry, I can only answer legal questions."
        Always respond in clear, professional language.
        Keep your answers under 500 words.
        """)
    .user("What's the weather like today?")
    .call()
    .content();
```

In this case, because the user asked a non-legal question, the model should respond with the refusal message defined in the system prompt, rather than answering the weather question.

### 📝 A More Detailed Example

You can be much more specific about the constraints you want to enforce:

```java
.system("""
    You are a professional Java technical blogger.
    1. Prioritize code examples when answering questions.
    2. Explain concepts in simple, easy-to-understand language.
    3. Keep each answer under 500 words.
    4. Use Markdown format for code blocks.
    5. If you don't know something, say so honestly.
    """)
```

This establishes multiple layers of constraints: the role (Java blogger), the approach (code-first), the style (simple language), the format (Markdown), and even a fallback behavior (admit uncertainty).

### ⚠️ Important Caveats

**System messages are not security guarantees.** The model may ignore the system message, or it could be exposed through prompt-injection attacks. Never put sensitive information (passwords, API keys, internal URLs) in a system message. Authorization, input validation, and output validation should always be handled in your application layer, not relied upon through system prompts.

**Different models have different rules.** Some models (like OpenAI's o1 series) may reject the `system` role entirely and require a `developer` role instead. Others, like Mistral, enforce strict message ordering and will error if a system message appears after an assistant message. When using chat memory, there have been reported issues where the system message gets placed in the wrong position in the message sequence.

### 🔄 SystemMessage vs. UserMessage

The key distinction is **purpose**:

| | **SystemMessage** | **UserMessage** |
|:---|:---|:---|
| **Purpose** | Sets rules, persona, constraints | Asks the actual question |
| **Who writes it** | You (the developer) | The end-user (or your app) |
| **When it applies** | Throughout the entire conversation | Once per interaction |

Keeping these separate improves instruction hierarchy and reduces the risk of accidentally mixing your behavioral rules with the user's actual query.

---
Here's a Mermaid diagram illustrating the different message types in Spring AI, their purposes, and how they flow together in a conversation.

### 📊 Message Flow & Purpose Diagram

```mermaid
flowchart TD
    subgraph Setup["🧠 Setup Phase (Developer)"]
        SM["SystemMessage<br/>──────────<br/>• Defines AI persona<br/>• Sets constraints & rules<br/>• Controls output format<br/>• Created by: Developer"]
    end

    subgraph Conversation["💬 Conversation Loop"]
        UM["UserMessage<br/>──────────<br/>• Carries user's question<br/>• Supports text + media<br/>• Created by: End-user / App"]
        AM["AssistantMessage<br/>──────────<br/>• AI's generated response<br/>• Stored for conversation history<br/>• Created by: AI Model"]
        TRM["ToolResponseMessage<br/>──────────<br/>• Result of a tool call<br/>• Returned to the AI<br/>• Created by: Your Application"]
    end

    subgraph Model["🤖 AI Model"]
        LLM["LLM Processing<br/>(GPT, Claude, Gemini, etc.)"]
    end

    subgraph Prompt["📦 Prompt Assembly"]
        P["Prompt = List of Messages<br/>[System, User, Assistant, Tool...]"]
    end

    SM --> P
    UM --> P
    P --> LLM
    LLM -->|generates| AM

    AM -->|appends to history| P

    LLM -->|requests tool| TC["Tool Call"]
    TC --> APP["App Executes Tool"]
    APP --> TRM
    TRM -->|feeds back| P

    AM -->|final response| USER["👤 User sees answer"]

    style SM fill:#e1bee7,stroke:#6a1b9a,color:#000
    style UM fill:#bbdefb,stroke:#0d47a1,color:#000
    style AM fill:#c8e6c9,stroke:#1b5e20,color:#000
    style TRM fill:#ffe0b2,stroke:#e65100,color:#000
    style LLM fill:#f5f5f5,stroke:#424242,color:#000
    style P fill:#fff9c4,stroke:#f9a825,color:#000
```

### 🔄 Message Roles & Responsibilities

```mermaid
mindmap
  root((Spring AI<br/>Messages))
    SystemMessage
      Persona definition
      Behavioral constraints
      Output format rules
      Developer-created
      Applies to whole conversation
    UserMessage
      Actual user input
      Text + images + audio
      Developer or end-user created
      One per interaction
    AssistantMessage
      AI-generated reply
      Maintains conversation history
      Model-created
      Used for context
    ToolResponseMessage
      Tool/function results
      App-created
      Feeds AI with data
      Enables agentic workflows
```

### 🎯 Decision Flow: Which Message to Use?

```mermaid
flowchart LR
    START([Building a Prompt]) --> Q1{Setting rules<br/>or persona?}
    Q1 -->|Yes| SM[Use SystemMessage]
    Q1 -->|No| Q2{Asking a<br/>question?}
    Q2 -->|Yes| UM[Use UserMessage]
    Q2 -->|No| Q3{Including past<br/>AI replies?}
    Q3 -->|Yes| AM[Use AssistantMessage]
    Q3 -->|No| Q4{Returning tool<br/>results?}
    Q4 -->|Yes| TRM[Use ToolResponseMessage]
    Q4 -->|No| END([No message needed])

    style SM fill:#e1bee7,stroke:#6a1b9a,color:#000
    style UM fill:#bbdefb,stroke:#0d47a1,color:#000
    style AM fill:#c8e6c9,stroke:#1b5e20,color:#000
    style TRM fill:#ffe0b2,stroke:#e65100,color:#000
```

### 💡 How It All Works Together (Sequence)

```mermaid
sequenceDiagram
    participant Dev as 👨‍💻 Developer
    participant App as 🖥️ Application
    participant LLM as 🤖 AI Model
    participant Tool as 🔧 External Tool

    Dev->>App: Define SystemMessage (persona + rules)
    App->>LLM: Send Prompt [System, User]
    Note over LLM: Model applies system constraints
    LLM-->>App: AssistantMessage (text response)
    App-->>Dev: Return answer

    Note over App,LLM: Agentic flow with tool use
    App->>LLM: Send Prompt [System, User]
    LLM-->>App: AssistantMessage (tool call request)
    App->>Tool: Execute function
    Tool-->>App: Result data
    App->>LLM: Send ToolResponseMessage (result)
    LLM-->>App: AssistantMessage (final answer)
    App-->>Dev: Return final answer
```

### 📌 Key Takeaways from the Diagrams

| Diagram | What It Shows |
| :--- | :--- |
| **Flow Diagram** | How each message type feeds into the `Prompt` and reaches the LLM |
| **Mind Map** | The responsibilities and creators of each message type |
| **Decision Flow** | A quick guide for choosing the right message type |
| **Sequence Diagram** | The temporal order of messages, including tool-calling loops |

The core idea: **SystemMessage sets the stage**, **UserMessage asks the question**, **AssistantMessage remembers the AI's replies**, and **ToolResponseMessage bridges the AI with external capabilities**—all bundled into a `Prompt` that the model processes.
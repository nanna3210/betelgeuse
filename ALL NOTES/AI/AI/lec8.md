---
notion_page_id: 3f5db6aa-17a8-8122-b22f-cd3402b60878
---
In Spring AI, a **PromptTemplate** is a reusable blueprint for creating prompts. Instead of hardcoding the entire text every time, you define a template string with **placeholders** (like `{topic}` or `{adjective}`) and then supply the actual values at runtime.

### 🎯 The Core Concept

Think of it like a "fill-in-the-blanks" form or a Mad Libs game. You design the structure of the prompt once, and dynamically inject user data or context whenever you need to send a request to the AI .

The class itself lives in `org.springframework.ai.chat.prompt` and implements interfaces that let you create either a rendered `String` or a complete `Prompt` object (which can hold multiple messages) .

### 💻 How It Works (Example)

The syntax uses curly braces `{}` for variables by default .

**1. Define the Template:**
```java
String templateText = "Tell me a {adjective} joke about {topic}.";
PromptTemplate promptTemplate = new PromptTemplate(templateText);
```

**2. Provide the Values (Variables):**
You supply a `Map` where the keys match the placeholder names .
```java
Map<String, Object> variables = Map.of(
    "adjective", "funny",
    "topic", "Java programming"
);
```

**3. Render or Create the Prompt:**
You can get the final string or a `Prompt` object ready for the AI .
```java
// Option A: Just render the String
String renderedPrompt = promptTemplate.render(variables);
// Result: "Tell me a funny joke about Java programming."

// Option B: Create a Prompt object for the ChatClient
Prompt prompt = promptTemplate.create(variables);
```

### 🔧 Specialized Templates

Spring AI provides subclasses for creating specific types of messages, which is useful when you need to set a role or system context .

| Template Class | Creates | Purpose |
| :--- | :--- | :--- |
| **`SystemPromptTemplate`** | `SystemMessage` | Defines the AI's persona, rules, or background . |
| **`AssistantPromptTemplate`** | `AssistantMessage` | Simulates a previous AI response in the conversation history . |
| **`FunctionPromptTemplate`** | `FunctionCallMessage` | Instructs the model to call a specific function/tool . |

### 💡 Why Use Them?

- **Reusability:** One template can handle hundreds of different user requests (e.g., "Introduce {language}") .
- **Maintainability:** You can update the prompt's structure or tone in one place without touching your Java logic .
- **Separation:** It cleanly separates your **developer instructions** (the template) from **user input** (the variables) .

### ⚠️ Important Notes

- **Missing Variables:** If you define a template with `{name}` but forget to pass it in the Map, Spring AI will throw an `IllegalStateException` .
- **Custom Delimiters:** If your prompt contains JSON, the default `{}` can cause conflicts. You can configure custom delimiters (like `<` and `>`) using `StTemplateRenderer.builder()` .
- **External Files:** Instead of hardcoding the template string, you can load it from a `.st` or `.txt` file in your `resources` folder using the `Resource` abstraction .
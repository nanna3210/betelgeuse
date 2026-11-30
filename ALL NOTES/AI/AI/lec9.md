---
notion_page_id: 3f5db6aa-17a8-81f6-bf5b-e0fe93df0caa
---
Here's a complete demo of using `@Value` to load a `.st` template file for a **System Message** acting as an **EmailAssistant**.

### 📁 Project Structure

```
src/main/resources/
└── email/
    └── system.st
```

### 📄 Step 1: Create the Template File

Create `src/main/resources/email/system.st`:

```text
You are an email assistant for {customerName}.

Your task is to help draft professional email responses.
Always address the customer by name and maintain a polite, helpful tone.

The customer's message is:
{customerMessage}

Draft a clear and professional response.
```

### 💻 Step 2: Create the Controller

```java
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.messages.Message;
import org.springframework.ai.chat.prompt.SystemPromptTemplate;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
public class EmailAssistantController {

    private final ChatClient chatClient;

    // Inject the .st template file from classpath
    @Value("classpath:/email/system.st")
    private Resource systemResource;

    public EmailAssistantController(ChatClient.Builder builder) {
        this.chatClient = builder.build();
    }

    @GetMapping("/email/draft")
    public String draftEmail(
            @RequestParam String customerName,
            @RequestParam String customerMessage) {

        // Create SystemPromptTemplate from the .st resource
        SystemPromptTemplate systemPromptTemplate = new SystemPromptTemplate(systemResource);

        // Bind dynamic variables to the template
        Message systemMessage = systemPromptTemplate.createMessage(Map.of(
                "customerName", customerName,
                "customerMessage", customerMessage
        ));

        // Send the system message (and any user message) to the AI
        return chatClient.prompt()
                .system(systemMessage.getText())  // Use the rendered system message
                .user("Please draft the response.")
                .call()
                .content();
    }
}
```

### 🔍 How It Works

| Step | What Happens |
| :--- | :--- |
| **1** | Spring injects the `.st` file as a `Resource` via `@Value`  |
| **2** | `SystemPromptTemplate` reads the file content from the resource  |
| **3** | `createMessage(Map)` replaces `{customerName}` and `{customerMessage}` with runtime values  |
| **4** | The rendered system message is passed to the ChatClient along with the user prompt  |

### ⚠️ Important Notes

**Variable names must match exactly.** The placeholders `{customerName}` and `{customerMessage}` in the `.st` file must match the keys in your `Map.of()` call. If a variable is missing, Spring AI throws an `IllegalStateException` .

**File extension doesn't matter.** `.st` is just a convention. The file is plain text, so `.txt` works identically .

**The `.st` file lives in `src/main/resources/`.** The `classpath:/` prefix in `@Value` references the root of your resources directory.

### 📊 Summary

This pattern cleanly separates **prompt content** from **Java code**. You can update the email assistant's persona or instructions by editing the `.st` file without recompiling, while customer-specific data (name, message) is injected dynamically at runtime.
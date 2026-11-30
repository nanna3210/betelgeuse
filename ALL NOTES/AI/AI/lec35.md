---
notion_page_id: 3f5db6aa-17a8-811a-8e0f-c82786f5d125
---
In **Spring AI**, this:

```java
chatClient
    .prompt()
    .tools(...)
```

means:

> **"Start an AI request and give the AI access to tools that it can choose to call."**

This is the foundation of **tool calling / function calling**.

---

## 1. `.tools()` vs `.user()`

They have completely different purposes:

```java
chatClient.prompt()
    .user("What is the weather in London?")
    .tools(weatherTool)
    .call();
```

Think of it as:

```text
.user()
   ↓
"What does the user want?"

.tools()
   ↓
"What capabilities can the AI use to accomplish it?"
```

So:

|Method|Purpose|
|---|---|
|`.user()`|Gives the AI the user's request|
|`.tools()`|Gives the AI access to functions/tools|
|`.advisors()`|Adds processing/context around the request|
|`.call()`|Executes the request|

---

# 2. Why does an AI need tools?

An LLM normally only knows how to **generate text**.

Suppose you ask:

```text
"What is the current temperature in London?"
```

The LLM itself doesn't have to know the current temperature.

Instead, you give it a tool:

```java
weatherTool
```

The flow becomes:

```text
User
 │
 │ "What's the weather in London?"
 ▼
LLM
 │
 │ Decides:
 │ "I need the weather tool"
 ▼
Weather Tool
 │
 │ API call
 ▼
Weather Service
 │
 │ 18°C
 ▼
LLM
 │
 │ Generates final response
 ▼
"You can expect 18°C in London."
```

---

# 3. Example of a custom tool

Suppose you have a Java method:

```java
public String getWeather(String city) {
    return "18°C and cloudy";
}
```

You can expose it as an AI tool.

For example, Spring AI supports `@Tool`:

```java
public class WeatherTools {

    @Tool(description = "Get the current weather for a city")
    public String getWeather(String city) {
        return "18°C and cloudy";
    }
}
```

Then:

```java
WeatherTools weatherTools = new WeatherTools();

String response = chatClient
        .prompt()
        .tools(weatherTools)
        .user("What is the weather in London?")
        .call()
        .content();
```

Now the model knows:

```text
Available tool:

getWeather(city)
```

---

# 4. Important: the LLM doesn't directly execute your Java method

This is a **very important concept**.

You might imagine:

```text
LLM
  ↓
Java method
```

But conceptually it works more like this:

```text
                 Spring AI
                    │
                    ▼
User ────────► Chat Model
                    │
                    │ Tool Call Request
                    │
                    ▼
              Tool Execution
                    │
                    ▼
             Java @Tool method
                    │
                    ▼
              Tool Result
                    │
                    ▼
                Chat Model
                    │
                    ▼
             Final Response
```

The model says something like:

```json
{
  "name": "getWeather",
  "arguments": {
    "city": "London"
  }
}
```

Spring AI receives that tool-call request and invokes your Java method.

Your method returns:

```text
18°C and cloudy
```

Spring AI sends that result back to the model.

Then the model produces the final answer.

---

# 5. Multiple tools

This is where tool calling becomes powerful.

```java
chatClient
    .prompt()
    .tools(
        weatherTools,
        calculatorTools,
        orderTools
    )
    .user("Calculate the total for my order and tell me the weather.")
    .call()
    .content();
```

The model can potentially choose:

```text
                    User
                     │
                     ▼
                    LLM
                     │
            ┌────────┼─────────┐
            ▼        ▼         ▼
        Weather   Calculator  Order
          Tool       Tool      Tool
            │         │         │
            └─────────┼─────────┘
                      ▼
                     LLM
                      │
                      ▼
                 Final answer
```

---

# 6. `.tools()` is different from `.advisors()`

This distinction is worth remembering for interviews.

### Advisor

```java
.advisors(memoryAdvisor)
```

An Advisor **intercepts/enriches the AI request/response**.

For example:

```text
User question
     ↓
Memory Advisor
     ↓
Add conversation history
     ↓
LLM
```

### Tool

```java
.tools(weatherTool)
```

A Tool gives the LLM an **external capability it can invoke**.

```text
User question
     ↓
LLM
     ↓
"I need weatherTool"
     ↓
Java method / API
     ↓
Result
     ↓
LLM
     ↓
Final answer
```

### Easy interview definition

> **An Advisor controls or enriches the interaction around an LLM call, while a Tool gives the LLM the ability to perform an external action or retrieve external data.**

---

## 7. The three things you've asked about

You can now think of this:

```java
chatClient
    .prompt()
    .advisors(...)
    .tools(...)
    .user(...)
    .call();
```

as:

```text
.prompt()
   │
   ├── .advisors()
   │       ↓
   │   "How should I process/enrich this request?"
   │
   ├── .tools()
   │       ↓
   │   "What capabilities can the AI use?"
   │
   ├── .user()
   │       ↓
   │   "What does the user want?"
   │
   └── .call()
           ↓
        Execute
```

And this is the key mental model:

**`user()` → request**

**`advisors()` → middleware/context**

**`tools()` → capabilities/actions**

**`call()` → execute the interaction**
---
notion_page_id: 3f5db6aa-17a8-8125-880a-caef54361033
---

**Structured Output Converters** in Spring AI convert the LLM's natural-language text into structured Java types (like classes, lists, or maps). They work in two steps: **inject formatting instructions before the call, then deserialize the response after the call** — so the AI's output can be reliably used by downstream code.

### 🎯 Core Principle: A Two-Way Converter

The `StructuredOutputConverter` interface extends both `Converter<String, T>` and `FormatProvider`, which defines its dual role:

| Phase | Role | What It Does |
| :--- | :--- | :--- |
| **Before LLM call** | `FormatProvider` | Injects format instructions (like JSON Schema) into the prompt to guide the model toward the target structure |
| **After LLM call** | `Converter<String, T>` | Parses the model's raw text response and deserializes it into the target Java type `T` |

### 📦 Available Converter Types

Spring AI provides several out-of-the-box implementations:

| Converter | Target Type | Purpose |
| :--- | :--- | :--- |
| **`BeanOutputConverter<T>`** | Java Bean / Record | Generates JSON Schema from a specified Java class, deserializes output into instances of that class |
| **`MapOutputConverter`** | `Map<String, Object>` | Instructs the model to generate RFC8259-compliant JSON, converts to a Map |
| **`ListOutputConverter`** | `List` | Instructs the model to generate comma-separated output, converts to a List |

### 💻 Usage Example

**Define the target type:**
```java
record ActorsFilms(String actor, List<String> movies) {}
```

**Use `BeanOutputConverter`:**
```java
BeanOutputConverter<ActorsFilms> converter = 
    new BeanOutputConverter<>(ActorsFilms.class);

String template = """
    Generate the filmography for a random actor.
    {format}
    """;

Prompt prompt = PromptTemplate.builder()
    .template(template)
    .variables(Map.of("format", converter.getFormat()))
    .build()
    .create();

ActorsFilms result = chatModel.call(prompt)
    .getResult()
    .getOutput()
    .getText()
    .transform(converter::convert);
```

The key idea: `getFormat()` injects format instructions into the prompt, and `convert()` transforms the returned text into the target object.

### ⚠️ Key Limitations and 2.0 Improvements

`StructuredOutputConverter` is a **best-effort** mechanism — the model may not follow format instructions, returning non-JSON text, missing fields, or extra explanations.

**Spring AI 2.0 introduced a two-layer solution:**

| Feature | Purpose | Mechanism |
| :--- | :--- | :--- |
| **`validateSchema()`** | Response-side safety net | On validation failure, appends the error back to the prompt and retries (default max 3 times), driven by `StructuredOutputValidationAdvisor` |
| **`useProviderStructuredOutput()`** | Request-side hard constraint | Sends the Schema as an API-level parameter to providers (OpenAI, Anthropic, Gemini, etc.) that support native structured output — the model layer enforces format compliance directly |

**Known limitations:** Ollama reasoning models may return plain text instead of JSON; OpenAI's native structured output API doesn't accept top-level array schemas — wrap Lists in a container Record.

### 📌 Note

The older `OutputParser`, `BeanOutputParser`, and similar classes were deprecated in 2024, replaced by the new `StructuredOutputConverter` family. The naming change reflects the fact that these components don't actually perform "parsing" in the traditional sense — they convert and format.
The `.entity()` method in Spring AI is the fluent API entry point for getting structured, typed output directly from a chat model. Instead of returning raw text, it maps the model's JSON response into a Java object you define.

### 🎯 Basic Usage

You define a Java record or class for the shape you want back, then call `.entity()` at the end of your chat request.

```java
record ActorsFilms(String actor, List<String> movies) {}

ActorsFilms films = chatClient.prompt()
    .user("Generate the filmography for a random actor.")
    .call()
    .entity(ActorsFilms.class);
```

The result is a typed `ActorsFilms` object ready to use in your code .

### ⚙️ How It Works Under the Hood

When you call `.entity()`, Spring AI does three things automatically :

1. **Schema Generation**: Uses Jackson to generate a JSON Schema from your Java type.
2. **Prompt Augmentation**: Appends the schema and formatting instructions to the prompt sent to the model.
3. **Deserialization**: Parses the model's JSON response back into your Java object.

### 📋 Generic Types (Lists, Maps)

For generic types like `List<ActorsFilms>`, use `ParameterizedTypeReference`:

```java
List<ActorsFilms> films = chatClient.prompt()
    .user("Generate filmographies for three random actors.")
    .call()
    .entity(new ParameterizedTypeReference<List<ActorsFilms>>() {});
```

### 🛡️ Reliability Switches

The default `.entity()` call has **no guarantees**—the model might return extra fields, omit required ones, or wrap JSON in prose . Spring AI 2.0 adds two optional switches via `EntityParamSpec`:

**1. `validateSchema()` — Self-Correcting Retry Loop**

Validates the response against the schema. If validation fails, the specific error is appended to the prompt and the call is retried (up to 3 attempts by default) .

```java
.entity(ActorsFilms.class, spec -> spec.validateSchema());
```

**2. `useProviderStructuredOutput()` — Native API-Level Constraint**

Sends the schema to the provider as an API-level field (rather than prompt text), so the provider's runtime enforces conformance. Supported by OpenAI, Anthropic, Gemini, Mistral, and some Ollama models .

```java
.entity(ActorsFilms.class, spec -> spec.useProviderStructuredOutput());
```

**Combining Both** — Use native output to minimize malformed responses, then `validateSchema()` to catch residual edge cases .

### ⚠️ Important Limitations

| Limitation | Detail |
| :--- | :--- |
| **`.call()` only** | `.entity()` is not available on streaming paths (`.stream()` returns text chunks, not typed objects)  |
| **No metadata access** | `.entity()` alone doesn't give you token usage or `ChatResponse` metadata. Use `.responseEntity()` instead if you need both  |
| **OpenAI top-level arrays** | OpenAI's Structured Outputs API rejects top-level JSON arrays. Wrap `List<T>` in a container record  |
| **Ollama reasoning models** | Models with "thinking" mode (e.g., `qwen3:8b`) may return plain text instead of JSON  |

### 💡 Customizing JSON Mapping

Use Jackson annotations to improve schema clarity and guide the model :

```java
record ChessChampion(
    @JsonProperty("firstName") String first,
    @JsonPropertyDescription("The years when they were world champions.")
    List<Integer> years
) {}
```

Expressive field names and descriptions improve response quality because the schema explicitly tells the model what each field means.
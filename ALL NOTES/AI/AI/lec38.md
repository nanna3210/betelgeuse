---
notion_page_id: 3f5db6aa-17a8-81d7-9893-f7b47c37aa36
---
No — **`@ToolParam` does not have to be inside your DTO/record.** In fact, I'd generally keep your DTO as a normal Java object and put tool-specific descriptions on the **tool method parameters** where possible.

For example, your original code is perfectly valid conceptually:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket"
)
String createTicket(
    @ToolParam(
        description = "Details to create a Support ticket"
    )
    TicketRequest ticketRequest,

    ToolContext toolContext
)
```

with:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {}
```

### So where does the information come from?

Spring AI sees:

```java
TicketRequest(
    String issue,
    String reason,
    String device
)
```

and needs to generate a schema for the tool input.

The `@ToolParam` annotation is primarily for describing **tool parameters to the model**.

For example:

```java
@Tool
String createTicket(
    @ToolParam(description = "Details of the support problem")
    TicketRequest ticketRequest,
    ToolContext toolContext
)
```

You're basically telling the model:

```text
createTicket requires:

ticketRequest
    ↓
Details of the support problem
```

Then the structure of `TicketRequest` tells Spring AI about its fields.

---

## If you want better descriptions for individual fields

You **can** put annotations on the record components if your Spring AI version supports that annotation target:

```java
public record TicketRequest(

    @ToolParam(description = "Short description of the technical problem")
    String issue,

    @ToolParam(description = "Reason or circumstances that caused the problem")
    String reason,

    @ToolParam(description = "Device affected by the problem")
    String device
) {}
```

Then the model gets more precise information:

```text
TicketRequest
├── issue
│   └── Short description of the technical problem
│
├── reason
│   └── Reason/circumstances that caused the problem
│
└── device
    └── Device affected by the problem
```

This can improve the LLM's ability to extract the right values.

---

# But there's an important distinction

`@ToolParam` isn't what **maps the text** to the field.

It doesn't do:

```java
issue = message;
```

Instead:

```text
User message
     ↓
     LLM
     ↓
Understands the meaning
     ↓
Creates structured arguments
     ↓
Spring AI deserializes
     ↓
TicketRequest
```

For example:

```text
User:

"My Dell laptop screen stopped working
after I dropped it yesterday."
```

LLM might generate:

```json
{
  "issue": "Screen stopped working",
  "reason": "Dropped it yesterday",
  "device": "Dell laptop"
}
```

Then Spring AI creates:

```java
new TicketRequest(
    "Screen stopped working",
    "Dropped it yesterday",
    "Dell laptop"
);
```

The `@ToolParam` descriptions simply help the model understand **what each parameter means**.

---

### One more thing about your current DTO

For a simple record like:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {}
```

I'd think of it as **your application's data model**, while:

```java
@Tool
@ToolParam
```

are **AI/tool metadata**.

So conceptually:

```text
TicketRequest
      │
      │ application data
      ▼
 issue / reason / device


@Tool / @ToolParam
      │
      │ instructions/metadata for tool calling
      ▼
 LLM understands what the tool expects
```

You **don't need `@ToolParam` just because you have a DTO**. Use it when you want to provide clearer tool/parameter descriptions to the model.
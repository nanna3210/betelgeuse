---
notion_page_id: 3f5db6aa-17a8-8129-9490-e28c330859fc
---

example
```java
RestController  
@RequestMapping ("/api/tools")  
public class HelpDeskController {  
    private final ChatClient    chatClient;  
    private final HelpDeskTools helpDeskTools;  
    public HelpDeskController(@Qualifier ("helpDeskChatClient") ChatClient chatClient,  
          HelpDeskTools helpDeskTools) {  
       this.chatClient = chatClient;  
       this.helpDeskTools = helpDeskTools;  
    }  
    @GetMapping ("/help-desk")  
    public ResponseEntity<String> helpDesk(@RequestHeader ("username") String username,  
          @RequestParam ("message") String message) {  
       String answer = chatClient.prompt()  
             .advisors(a -> a.param(CONVERSATION_ID, username))  
             .user(message)  
             .tools(helpDeskTools)  
             .toolContext( Map.of("username", username))  
             .call().content();  
       return ResponseEntity.ok(answer);  
    }  
}
```

```java
@Service  
@RequiredArgsConstructor  
public class HelpDeskTicketService {  
    private final HelpDeskTicketRepository helpDeskTicketRepository;  
    public HelpDeskTicket createTicket( TicketRequest ticketInput, String username) {  
       HelpDeskTicket ticket = HelpDeskTicket.builder()  
             .issue(ticketInput.issue())  
             .username(username)  
             .status("OPEN")  
             .createdAt(LocalDateTime.now())  
             .eta( LocalDateTime.now().plusDays(7))  
             .build();  
       return helpDeskTicketRepository.save(ticket);  
    }  
    public List < HelpDeskTicket > getTicketsByUsername(String username) {  
       return helpDeskTicketRepository.findByUsername(username);  
    }  
    }
```

```java
@Component  
@RequiredArgsConstructor  
public class HelpDeskTools {  
    private static final Logger LOGGER = LoggerFactory.getLogger(HelpDeskTools.class);  
    private final HelpDeskTicketService service;  
    @Tool (name = "createTicket", description = "Create the Support Ticket", returnDirect = true)  
    String createTicket(@ToolParam (description = "Details to create a Support ticket") TicketRequest ticketRequest, ToolContext toolContext) {  
       String username = (String) toolContext.getContext().get("username");  
       LOGGER.info("Creating support ticket for user: {} with details: {}", username, ticketRequest);  
       HelpDeskTicket savedTicket = service.createTicket(ticketRequest,username);  
       LOGGER.info("Ticket created successfully. Ticket ID: {}, Username: {}", savedTicket.getId(), savedTicket.getUsername());  
       return "Ticket #" + savedTicket.getId() + " created successfully for user " + savedTicket.getUsername();  
    }  
    @Tool(description = "Fetch the status of the tickets based on a given username")  
    List<HelpDeskTicket> getTicketStatus(ToolContext toolContext) {  
       String username = (String) toolContext.getContext().get("username");  
       LOGGER.info("Fetching tickets for user: {}", username);  
       List <HelpDeskTicket> tickets =  service.getTicketsByUsername(username);  
       LOGGER.info("Found {} tickets for user: {}", tickets.size(), username);  
       // throw new RuntimeException("Unable to fetch ticket status");  
       return tickets;  
    }  
}
```
```java
@Configuration  
public class HelpDeskChatClientConfig {  
    @Value ("classpath:/promptTemplates/helpDeskSystemPromptTemplate.st")  
    Resource systemPromptTemplate;  
    @Bean ("helpDeskChatClient")  
    public ChatClient chatClient(ChatClient.Builder chatClientBuilder,  
          ChatMemory chatMemory, TimeTools timeTools) {  
       Advisor loggerAdvisor     = new SimpleLoggerAdvisor ();  
       Advisor tokenUsageAdvisor = new TokenUsageAuditAdvisor ();  
       Advisor memoryAdvisor = MessageChatMemoryAdvisor.builder(chatMemory).build();  
       return chatClientBuilder  
             .defaultSystem(systemPromptTemplate)  
             .defaultTools(timeTools)  
             .defaultAdvisors( List.of(loggerAdvisor, memoryAdvisor,tokenUsageAdvisor))  
             .build();  
    }  
    //    @Bean  
    //    ToolExecutionExceptionProcessor toolExecutionExceptionProcessor() {    //        return new DefaultToolExecutionExceptionProcessor(true);    //    }          
}
```

Absolutely. This example combines **Spring AI ChatClient + Advisors + Chat Memory + Tool Calling + ToolContext + structured tool arguments + your Service + Repository**.

The easiest way to understand it is to trace **one complete conversation** from HTTP request → LLM → tool → database → LLM → HTTP response.

---

# 1. First understand the architecture

Your application is essentially:

```text
                     ┌──────────────────────┐
                     │       Client         │
                     │ Browser / Postman    │
                     └──────────┬───────────┘
                                │
                         HTTP GET Request
                                │
                                ▼
                     ┌──────────────────────┐
                     │ HelpDeskController   │
                     └──────────┬───────────┘
                                │
                         ChatClient.prompt()
                                │
                 ┌──────────────┼───────────────┐
                 │              │               │
                 ▼              ▼               ▼
             Advisor          User           Tools
            (Memory)        Message       HelpDeskTools
                 │              │               │
                 └──────────────┼───────────────┘
                                │
                                ▼
                         ┌────────────┐
                         │  Chat LLM  │
                         └─────┬──────┘
                               │
                     decides whether
                       to call a tool
                               │
                ┌──────────────┴─────────────┐
                │                            │
                ▼                            ▼
       getTicketStatus()             createTicket()
                │                            │
                └──────────────┬─────────────┘
                               ▼
                    HelpDeskTicketService
                               │
                               ▼
                    HelpDeskTicketRepository
                               │
                               ▼
                          Database
```

There are **four major layers** here:

```text
Controller
    ↓
ChatClient / AI orchestration
    ↓
Tools
    ↓
Service
    ↓
Repository
    ↓
Database
```

---

# 2. Your request enters the Controller

You have:

```java
@GetMapping("/help-desk")
public ResponseEntity<String> helpDesk(
        @RequestHeader("username") String username,
        @RequestParam("message") String message) {
```

Suppose Postman sends:

```http
GET /api/tools/help-desk?message=My+laptop+is+not+working
username=naba
```

Spring MVC extracts:

```text
username = "naba"

message = "My laptop is not working"
```

So your controller has:

```java
username = "naba";
message  = "My laptop is not working";
```

---

# 3. `chatClient.prompt()`

Then:

```java
chatClient.prompt()
```

starts constructing an AI request.

Nothing has been sent to the LLM yet.

Think:

```text
ChatClient
   │
   ▼
Create a new Chat Request
```

---

# 4. `.advisors(...)`

You have:

```java
.advisors(a -> a.param(CONVERSATION_ID, username))
```

This is important because you're using **Chat Memory**.

You're essentially saying:

```text
For this request:

conversationId = "naba"
```

So if:

```text
username = naba
```

then:

```text
CONVERSATION_ID = naba
```

The Advisor can use that conversation ID to retrieve the correct conversation history.

---

# 5. Why is `username` being used as `conversationId`?

Imagine:

### First request

```text
username = naba
conversationId = naba
```

Conversation:

```text
User: My laptop isn't working
AI: Would you like me to create a ticket?
```

Memory associates those messages with:

```text
conversationId = naba
```

Then another request:

```text
username = naba
message = Yes, create one
```

The Advisor uses:

```text
conversationId = naba
```

and retrieves the previous conversation:

```text
User: My laptop isn't working
AI: Would you like me to create a ticket?
User: Yes, create one
```

That context allows the LLM to understand what:

> "Yes, create one"

means.

---

# 6. Important distinction: Advisor vs Tool

Your code has:

```java
.advisors(...)
```

and:

```java
.tools(helpDeskTools)
```

They are **not the same thing**.

### Advisor

```java
.advisors(...)
```

is involved in the **processing of the AI interaction**.

In your example, it is being used for **conversation memory**.

### Tool

```java
.tools(helpDeskTools)
```

gives the LLM **capabilities that it can invoke**.

So:

```text
Advisor
   ↓
"Give the LLM conversation history"

Tool
   ↓
"Give the LLM the ability to check/create tickets"
```

---

# 7. `.user(message)`

Next:

```java
.user(message)
```

adds:

```text
USER:
My laptop is not working
```

to the request.

At this point conceptually you have:

```text
Conversation ID:
naba

User message:
"My laptop is not working"
```

---

# 8. `.tools(helpDeskTools)`

Now the really interesting part:

```java
.tools(helpDeskTools)
```

`HelpDeskTools` is:

```java
@Component
@RequiredArgsConstructor
public class HelpDeskTools {
```

Because it's a Spring `@Component`, Spring creates an instance of it.

Because of:

```java
@RequiredArgsConstructor
```

Spring/Lombok creates the constructor for:

```java
private final HelpDeskTicketService service;
```

Conceptually:

```java
public HelpDeskTools(HelpDeskTicketService service) {
    this.service = service;
}
```

So your object looks like:

```text
HelpDeskTools
      │
      ▼
HelpDeskTicketService
      │
      ▼
HelpDeskTicketRepository
```

---

# 9. What does Spring AI discover inside `HelpDeskTools`?

It finds:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket",
    returnDirect = true
)
String createTicket(...)
```

and:

```java
@Tool(
    description = "Fetch the status of the tickets based on a given username"
)
List<HelpDeskTicket> getTicketStatus(...)
```

So Spring AI exposes two tools to the model:

```text
Tool 1
────────────────────────────
Name:
createTicket

Description:
Create the Support Ticket


Tool 2
────────────────────────────
Name:
getTicketStatus

Description:
Fetch the status of the tickets
based on a given username
```

The LLM doesn't see your Java implementation.

It sees the **tool metadata/schema**.

---

# 10. What does `createTicket()` tell the LLM?

You have:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket",
    returnDirect = true
)
String createTicket(
    @ToolParam(
        description = "Details to create a Support ticket"
    )
    TicketRequest ticketRequest,

    ToolContext toolContext)
```

The important information is:

```text
Tool name:
createTicket

Description:
Create the Support Ticket

Input:
TicketRequest

TicketRequest:
    issue : String
```

Because:

```java
public record TicketRequest(String issue) {
}
```

Spring AI can derive the structured input schema.

Conceptually the model gets something like:

```json
{
  "name": "createTicket",
  "description": "Create the Support Ticket",
  "inputSchema": {
    "type": "object",
    "properties": {
      "issue": {
        "type": "string"
      }
    }
  }
}
```

The exact schema sent depends on the model/provider, but conceptually this is what is happening.

---

# 11. What about `getTicketStatus()`?

You have:

```java
@Tool(
    description = "Fetch the status of the tickets based on a given username"
)
List<HelpDeskTicket> getTicketStatus(
        ToolContext toolContext) {
```

Notice something important:

There is **no username parameter**.

Instead:

```java
ToolContext toolContext
```

provides the username.

This is deliberate.

You don't want the LLM to decide:

```text
username = "some-other-user"
```

Instead, your application already knows the authenticated/request username and provides it through `ToolContext`.

---

# 12. `.toolContext(...)`

Your controller has:

```java
.toolContext(Map.of("username", username))
```

If:

```text
username = naba
```

then this becomes conceptually:

```java
Map.of(
    "username",
    "naba"
)
```

So:

```text
ToolContext
└── context
    └── username = "naba"
```

This is **application-provided context**.

The important part is:

> `ToolContext` is not something the LLM generates.

Your application supplies it.

---

# 13. How does `ToolContext` reach the tool?

Suppose the LLM decides:

```text
Call getTicketStatus
```

Spring AI's tool execution mechanism invokes:

```java
getTicketStatus(toolContext)
```

Spring AI supplies the `ToolContext` you provided earlier.

Then:

```java
String username =
    (String) toolContext
        .getContext()
        .get("username");
```

works approximately like:

```text
ToolContext
     │
     ▼
getContext()
     │
     ▼
Map
     │
     ▼
"username" → "naba"
```

Therefore:

```java
username = "naba";
```

---

# 14. Then your tool calls the Service

Your tool does:

```java
List<HelpDeskTicket> tickets =
        service.getTicketsByUsername(username);
```

So:

```text
LLM
 ↓
getTicketStatus()
 ↓
ToolContext
 ↓
username = "naba"
 ↓
HelpDeskTicketService
 ↓
getTicketsByUsername("naba")
```

Your service:

```java
public List<HelpDeskTicket> getTicketsByUsername(
        String username) {

    return helpDeskTicketRepository
            .findByUsername(username);
}
```

Then repository queries the database.

Conceptually:

```sql
SELECT *
FROM help_desk_ticket
WHERE username = 'naba';
```

Suppose database returns:

```text
[
   Ticket #10
]
```

The service returns it.

Then the tool returns it.

Then Spring AI gives the tool result back to the LLM.

---

# 15. Now the LLM sees the tool result

The conversation effectively becomes:

```text
USER:
My laptop is not working

LLM:
I need to check the user's existing tickets.

TOOL CALL:
getTicketStatus()

TOOL RESULT:
[]
```

The LLM now knows:

```text
There are no existing tickets.
```

It can respond:

> "I couldn't find an existing support ticket. Would you like me to create one?"

---

# 16. Then the user says "Yes"

Now the user sends another HTTP request:

```text
username = naba

message = "Yes, create a ticket for my laptop problem"
```

Your controller runs again.

And importantly:

```java
.advisors(a -> a.param(CONVERSATION_ID, username))
```

again gives:

```text
conversationId = naba
```

So the memory advisor can provide the previous conversation.

The LLM now has context similar to:

```text
Previous:

USER:
My laptop is not working

AI:
I couldn't find an existing support ticket.
Would you like me to create one?

Current:

USER:
Yes, create a ticket for my laptop problem
```

Now the model can determine:

```text
The user wants me to call createTicket.
```

---

# 17. The LLM generates a tool call

It might conceptually generate:

```json
{
  "name": "createTicket",
  "arguments": {
    "ticketRequest": {
      "issue": "Laptop is not working"
    }
  }
}
```

Again, the exact wire representation varies by model/provider, but conceptually that's what's happening.

---

# 18. How does JSON become `TicketRequest`?

This is the part that often confuses people.

You have:

```java
public record TicketRequest(String issue) {
}
```

The LLM produces structured arguments corresponding to:

```text
issue = "Laptop is not working"
```

Spring AI's tool infrastructure uses the tool's parameter/schema information to convert the structured tool-call arguments into the Java parameter expected by your method.

So conceptually:

```text
LLM
 │
 │ {
 │   "issue": "Laptop is not working"
 │ }
 ▼
Spring AI
 │
 │ conversion/deserialization
 ▼
TicketRequest
 │
 │ issue()
 ▼
"Laptop is not working"
```

Therefore your method gets:

```java
TicketRequest ticketRequest
```

where:

```java
ticketRequest.issue()
```

returns:

```text
"Laptop is not working"
```

---

# 19. What happens to `ToolContext` during this call?

At the same time:

```java
ToolContext toolContext
```

is supplied by Spring AI from the context you configured:

```java
.toolContext(
    Map.of("username", username)
)
```

So your method effectively receives:

```text
createTicket(
    TicketRequest {
        issue = "Laptop is not working"
    },

    ToolContext {
        username = "naba"
    }
)
```

That's an extremely useful mental model.

---

# 20. Now `createTicket()` executes

Your code:

```java
String username =
    (String) toolContext
        .getContext()
        .get("username");
```

gives:

```text
username = "naba"
```

Then:

```java
HelpDeskTicket savedTicket =
        service.createTicket(
            ticketRequest,
            username
        );
```

calls your service.

---

# 21. Your Service creates the entity

Your service:

```java
public HelpDeskTicket createTicket(
        TicketRequest ticketInput,
        String username) {

    HelpDeskTicket ticket =
        HelpDeskTicket.builder()
            .issue(ticketInput.issue())
            .username(username)
            .status("OPEN")
            .createdAt(LocalDateTime.now())
            .eta(LocalDateTime.now().plusDays(7))
            .build();

    return helpDeskTicketRepository.save(ticket);
}
```

Now substitute the actual values:

```java
TicketRequest ticketInput
    ↓
issue = "Laptop is not working"

username
    ↓
"naba"
```

So your entity becomes conceptually:

```java
HelpDeskTicket.builder()
    .issue("Laptop is not working")
    .username("naba")
    .status("OPEN")
    .createdAt(now)
    .eta(now.plusDays(7))
    .build();
```

Result:

```text
HelpDeskTicket
────────────────────────────
id          = 123
issue       = Laptop is not working
username    = naba
status      = OPEN
createdAt   = ...
eta         = ...
```

Then:

```java
helpDeskTicketRepository.save(ticket);
```

persists it.

---

# 22. Now your tool returns

Your tool does:

```java
return "Ticket #" +
       savedTicket.getId() +
       " created successfully for user " +
       savedTicket.getUsername();
```

Suppose ID is `123`.

The tool result becomes:

```text
Ticket #123 created successfully for user naba
```

---

# 23. What does `returnDirect = true` mean?

This is particularly important.

You have:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket",
    returnDirect = true
)
```

Normally, the tool result can be returned to the model so that the LLM can formulate a final response.

Conceptually:

```text
Tool
 ↓
"Ticket #123 created..."
 ↓
LLM
 ↓
"Your ticket #123 has been created."
```

With:

```java
returnDirect = true
```

you are telling Spring AI that the tool's result should be treated as the direct result of the interaction rather than requiring another model response round. This can avoid an unnecessary extra LLM call.

So:

```text
createTicket()
      │
      ▼
"Ticket #123 created successfully..."
      │
      ▼
HTTP Response
```

instead of:

```text
createTicket()
      │
      ▼
Tool result
      │
      ▼
LLM again
      │
      ▼
Final natural-language response
      │
      ▼
HTTP Response
```

That's one reason `returnDirect` is useful for actions where the tool already produces the desired final response.

---

# 24. Complete flow — first request

Let's put it all together.

User sends:

```http
GET /api/tools/help-desk
username=naba
message=My laptop is not working
```

### Step 1 — Controller

```text
username = naba
message = My laptop is not working
```

### Step 2 — ChatClient

```java
chatClient.prompt()
```

### Step 3 — Advisor

```java
.advisors(a -> a.param(CONVERSATION_ID, username))
```

```text
conversationId = naba
```

Memory for conversation `naba` is made available according to your configured memory advisor.

### Step 4 — User message

```java
.user(message)
```

```text
"My laptop is not working"
```

### Step 5 — Tools

```java
.tools(helpDeskTools)
```

LLM gets access to:

```text
getTicketStatus()
createTicket(TicketRequest)
```

### Step 6 — Tool context

```java
.toolContext(Map.of("username", username))
```

```text
ToolContext:
    username = naba
```

### Step 7 — LLM

LLM decides:

```text
I should check existing tickets.
```

### Step 8 — Tool call

```text
getTicketStatus()
```

### Step 9 — ToolContext

```java
toolContext.getContext().get("username")
```

returns:

```text
naba
```

### Step 10 — Service

```java
service.getTicketsByUsername("naba")
```

### Step 11 — Repository

```text
Database query
```

### Step 12 — Result

Suppose:

```text
[]
```

### Step 13 — LLM

```text
"No existing ticket found.
Would you like me to create one?"
```

### Step 14 — HTTP response

```text
HTTP 200
```

with that answer.

---

# 25. Complete flow — second request

User:

```http
GET /api/tools/help-desk
username=naba
message=Yes, create a ticket
```

### Controller

```text
username = naba
message = Yes, create a ticket
```

### Advisor

```text
conversationId = naba
```

Memory provides previous conversation.

### LLM understands

```text
Previous:
"My laptop is not working"

Assistant:
"Would you like me to create a ticket?"

Current:
"Yes, create a ticket"
```

Therefore:

```text
Call createTicket
```

### Tool arguments

```json
{
  "issue": "Laptop is not working"
}
```

### Spring AI conversion

```text
TicketRequest
    issue = "Laptop is not working"
```

### ToolContext

```text
username = naba
```

### Service

```java
service.createTicket(
    ticketRequest,
    "naba"
);
```

### Entity

```text
issue = Laptop is not working
username = naba
status = OPEN
createdAt = now
eta = now + 7 days
```

### Repository

```text
INSERT INTO help_desk_ticket ...
```

### Tool

Returns:

```text
Ticket #123 created successfully for user naba
```

Because:

```java
returnDirect = true
```

that result can be returned directly rather than sent back through another LLM generation step.

---

# 26. The most important mental model

Remember these three different data paths:

```text
                  ┌─────────────────────────────┐
                  │          CONTROLLER         │
                  └──────────────┬──────────────┘
                                 │
                    ┌────────────┴────────────┐
                    │                         │
                    ▼                         ▼
              USER MESSAGE               USERNAME
                    │                         │
                    ▼                         ▼
                 .user()              .toolContext()
                    │                         │
                    ▼                         ▼
                   LLM                    Tool
                    │                         │
                    │                         │
                    │                  ToolContext
                    │                         │
                    │                         ▼
                    │                    Service
                    │
                    │
                    ▼
              TOOL DECISION
                    │
                    ▼
             Tool arguments
                    │
                    ▼
              TicketRequest
                    │
                    ▼
                  Tool
```

### `message`

Comes from:

```java
.user(message)
```

and is intended for the **LLM**.

### `username`

Comes from:

```java
.toolContext(Map.of("username", username))
```

and is intended for **your tool/application**, not the LLM.

### `TicketRequest`

Comes from the **LLM's structured tool-call arguments** and Spring AI converts those arguments into your Java object.

---

# 27. Why this design is powerful

Your controller doesn't have to write:

```java
if (message.contains("create ticket")) {
    ...
}

if (message.contains("status")) {
    ...
}
```

Instead, you expose capabilities:

```java
@Tool
createTicket(...)

@Tool
getTicketStatus(...)
```

and the LLM determines which capability is appropriate based on:

```text
User message
+
Conversation history
+
Tool names
+
Tool descriptions
+
Tool parameter schemas
```

Your actual business logic remains here:

```text
Controller
     ↓
ChatClient
     ↓
LLM decides tool
     ↓
HelpDeskTools
     ↓
HelpDeskTicketService
     ↓
Repository
     ↓
Database
```

The **LLM decides what operation is needed**, but your **Java application still performs the actual operation**.

That distinction is the heart of Spring AI tool calling.



Yes — **this is the exact part that usually feels like magic**, but there is a very concrete mechanism behind it.

The key thing is:

> **`.user(message)` does NOT directly convert the message into `TicketRequest`.**
> 
> The **LLM first decides to call `createTicket` and generates structured arguments**. Spring AI then converts those arguments into your `TicketRequest` Java object.

Let's trace it.

---

# 1. Your current code

You have:

```java
.user(message)
.tools(helpDeskTools)
```

and:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket"
)
String createTicket(
    @ToolParam(description = "Details to create a Support ticket")
    TicketRequest ticketRequest,
    ToolContext toolContext
)
```

with:

```java
public record TicketRequest(String issue) {
}
```

Suppose the user sends:

```text
My laptop screen is broken
```

You might think:

```text
.user(message)
       ↓
TicketRequest
       ↓
issue = "My laptop screen is broken"
```

**That's not actually what happens.**

---

# 2. What actually happens

The flow is:

```text
.user(message)
      ↓
LLM receives the user message
      ↓
LLM decides:
"I should call createTicket"
      ↓
LLM generates STRUCTURED arguments
      ↓
Spring AI receives those arguments
      ↓
Spring AI converts them to TicketRequest
      ↓
createTicket(TicketRequest, ToolContext)
```

So there is an important middle step:

```text
              NOT DIRECT

"user message"
      │
      │
      ▼
     LLM
      │
      │ generates
      ▼
Tool-call arguments
      │
      ▼
Spring AI conversion
      │
      ▼
TicketRequest
```

---

# 3. Let's use your simple `TicketRequest`

You have:

```java
public record TicketRequest(String issue) {
}
```

The LLM sees your tool definition.

Conceptually, Spring AI tells the model:

```text
Tool name: createTicket

Description:
Create the Support Ticket

Input:
TicketRequest

Fields:
    issue: String
```

The model therefore knows that if it calls `createTicket`, it needs to provide an `issue`.

---

# 4. User sends this

```text
My laptop screen is broken
```

Your code:

```java
.user(message)
```

means the LLM receives:

```text
USER:
My laptop screen is broken
```

The LLM then decides:

```text
I should create a support ticket.
```

And it generates something conceptually like:

```json
{
  "issue": "My laptop screen is broken"
}
```

**This JSON/structured tool argument is the important missing piece.**

---

# 5. Spring AI then maps this

Spring AI sees:

```json
{
  "issue": "My laptop screen is broken"
}
```

and knows your Java method expects:

```java
TicketRequest ticketRequest
```

and your record has:

```java
public record TicketRequest(String issue) {}
```

So it deserializes the structured arguments into:

```java
new TicketRequest(
    "My laptop screen is broken"
);
```

Then your method gets:

```java
createTicket(
    ticketRequest,
    toolContext
);
```

and:

```java
ticketRequest.issue()
```

returns:

```text
My laptop screen is broken
```

---

# 6. Now your bigger example

Suppose you change your record to:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {
}
```

Now Spring AI exposes a tool schema conceptually like:

```json
{
  "type": "object",
  "properties": {
    "issue": {
      "type": "string"
    },
    "reason": {
      "type": "string"
    },
    "device": {
      "type": "string"
    }
  }
}
```

The LLM now knows:

> If I call `createTicket`, I need to provide `issue`, `reason`, and `device`.

---

# 7. User says something natural

Suppose the user says:

> "My Dell laptop screen stopped working because I accidentally dropped it yesterday."

Notice the user **didn't explicitly write**:

```text
issue = ...
reason = ...
device = ...
```

It's just natural language.

The LLM interprets it.

It might generate:

```json
{
  "issue": "Screen is not working",
  "reason": "Laptop was accidentally dropped",
  "device": "Dell laptop"
}
```

Spring AI then converts that into:

```java
new TicketRequest(
    "Screen is not working",
    "Laptop was accidentally dropped",
    "Dell laptop"
);
```

Your tool receives:

```java
TicketRequest ticketRequest
```

and:

```java
ticketRequest.issue()
```

returns:

```text
Screen is not working
```

```java
ticketRequest.reason()
```

returns:

```text
Laptop was accidentally dropped
```

```java
ticketRequest.device()
```

returns:

```text
Dell laptop
```

---

# 8. This is why the Tool description matters

Suppose you have:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket"
)
```

and:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {}
```

The model has information about the tool and its expected parameters.

But **you should make the descriptions much clearer**.

For example:

```java
public record TicketRequest(

    @ToolParam(
        description = "Short description of the technical problem"
    )
    String issue,

    @ToolParam(
        description = "Reason or circumstances that caused the problem"
    )
    String reason,

    @ToolParam(
        description = "Device affected by the problem, such as laptop, phone, or printer"
    )
    String device
) {}
```

Depending on the Spring AI version and annotation placement supported by your setup, parameter metadata can be exposed to the model.

Now the model has much better information about what each field means.

---

# 9. Think of the LLM as a JSON generator

This mental model will make everything much easier.

Forget Java for a moment.

Imagine your tool requires:

```text
createTicket
```

with:

```text
issue
reason
device
```

The LLM's job is basically:

```text
Natural language
       ↓
Understand intent
       ↓
Extract information
       ↓
Generate structured tool arguments
```

For example:

```text
"My Dell laptop screen stopped working
after I dropped it yesterday."

             ↓

{
   "issue": "Screen stopped working",
   "reason": "Laptop was dropped",
   "device": "Dell laptop"
}
```

Then Spring AI takes over:

```text
JSON arguments
      ↓
Java object
      ↓
TicketRequest
```

---

# 10. What if the user gives incomplete information?

This is where it gets interesting.

Suppose:

```text
"My laptop is broken."
```

The LLM may only know:

```text
issue = "Laptop is broken"
device = "laptop"
```

But it doesn't know the reason.

So depending on the model/tool configuration, it might produce:

```json
{
  "issue": "Laptop is broken",
  "device": "laptop"
}
```

with `reason` missing/null, **or** it may ask the user:

> "What caused the laptop problem?"

This behavior depends on your schema, model, instructions, and whether the field is required.

---

# 11. You can make the fields required

This is where tool schema design becomes important.

Suppose your business rule is:

```text
issue → required
reason → required
device → required
```

Then your application should communicate that requirement clearly through the tool/input schema and instructions.

You could also instruct the model:

```text
Before creating a ticket, make sure you have:
- issue
- reason
- device

If any information is missing, ask the user for it.
Do not call createTicket until all required information is available.
```

Then:

```text
User:
"My laptop is broken."

             ↓

LLM

"I know:
device = laptop
issue = laptop is broken

I don't know:
reason

             ↓

Ask user:

"What caused the laptop problem?"
```

User:

```text
"I accidentally dropped it."
```

Then the LLM now has:

```json
{
  "issue": "Laptop is broken",
  "reason": "Accidentally dropped it",
  "device": "laptop"
}
```

and calls the tool.

---

# 12. Very important: the LLM is doing the semantic mapping

This is the part you were asking about.

There isn't a Java mapping like:

```java
ticketRequest.setIssue(message);
```

There is no code saying:

```java
issue = message;
```

Instead:

```text
                 USER
                  │
                  │
                  ▼
        "My Dell laptop screen
         broke after I dropped it"
                  │
                  ▼
                 LLM
                  │
                  │ Understands meaning
                  │
                  ▼
       ┌──────────────────────┐
       │ Structured arguments │
       └──────────────────────┘
                  │
                  ▼
       {
         "issue": "Screen broke",
         "reason": "Dropped it",
         "device": "Dell laptop"
       }
                  │
                  ▼
              Spring AI
                  │
                  ▼
          TicketRequest
```

That's the key.

---

# 13. Let's compare it with normal Java

Normally you might do:

```java
TicketRequest request =
    new TicketRequest(
        message,
        ???,
        ???
    );
```

Java cannot understand:

```text
"My Dell laptop screen broke after I dropped it"
```

and automatically know what part is `issue`, what part is `reason`, etc.

But an LLM can interpret the natural language.

So the LLM essentially acts as the **semantic extraction layer**:

```text
Natural language
       ↓
      LLM
       ↓
Structured data
       ↓
Java object
```

---

# 14. What happens inside your `createTicket()` call?

Let's take:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {}
```

User:

```text
"My Dell laptop screen stopped working
because I dropped it yesterday."
```

LLM decides:

```json
{
  "issue": "Screen stopped working",
  "reason": "Dropped the laptop yesterday",
  "device": "Dell laptop"
}
```

Spring AI converts:

```java
TicketRequest(
    issue = "Screen stopped working",
    reason = "Dropped the laptop yesterday",
    device = "Dell laptop"
)
```

Then:

```java
createTicket(ticketRequest, toolContext)
```

Inside:

```java
ticketRequest.issue()
```

→ `"Screen stopped working"`

```java
ticketRequest.reason()
```

→ `"Dropped the laptop yesterday"`

```java
ticketRequest.device()
```

→ `"Dell laptop"`

---

# 15. And `ToolContext` is completely separate

This is worth emphasizing because you have both mechanisms at the same time.

You have:

```java
.toolContext(
    Map.of("username", username)
)
```

and:

```java
.user(message)
```

These have different purposes.

```text
                     Controller
                         │
          ┌──────────────┴───────────────┐
          │                              │
          ▼                              ▼
    .user(message)                .toolContext(...)
          │                              │
          ▼                              ▼
         LLM                         ToolContext
          │                              │
          │                              │
          ▼                              ▼
  Generates arguments               username
          │                              │
          ▼                              │
    TicketRequest                      │
          │                              │
          └──────────────┬───────────────┘
                         ▼
                  createTicket()
```

So:

### LLM-generated

```java
TicketRequest
```

contains:

```text
issue
reason
device
```

### Application-generated

```java
ToolContext
```

contains:

```text
username
```

---

# 16. One complete example

Suppose:

```java
public record TicketRequest(
    String issue,
    String reason,
    String device
) {}
```

User sends:

```text
"My iPhone won't charge because I dropped it
in water yesterday."
```

Your controller:

```java
.user(message)
```

The LLM gets:

```text
My iPhone won't charge because I dropped it
in water yesterday.
```

Tool schema says:

```text
createTicket(
    TicketRequest {
        issue
        reason
        device
    }
)
```

The LLM generates:

```json
{
  "issue": "iPhone won't charge",
  "reason": "Dropped in water",
  "device": "iPhone"
}
```

Spring AI converts it to:

```java
TicketRequest request =
    new TicketRequest(
        "iPhone won't charge",
        "Dropped in water",
        "iPhone"
    );
```

And separately:

```java
ToolContext
```

contains:

```text
username = "naba"
```

So the actual Java invocation becomes conceptually:

```java
createTicket(
    new TicketRequest(
        "iPhone won't charge",
        "Dropped in water",
        "iPhone"
    ),
    toolContext
);
```

That's the whole mechanism.

---

# 17. The single diagram I'd remember

```text
                    HTTP REQUEST
                         │
                         ▼
               message = "My Dell
               laptop broke after
               I dropped it"
                         │
                         ▼
                 .user(message)
                         │
                         ▼
                       LLM
                         │
             Understands natural language
                         │
                         ▼
                Tool: createTicket
                         │
                         ▼
              Generates structured args
                         │
                         ▼
          ┌─────────────────────────────┐
          │ {                           │
          │   "issue": "Laptop broke",  │
          │   "reason": "Dropped it",    │
          │   "device": "Dell laptop"   │
          │ }                           │
          └──────────────┬──────────────┘
                         │
                         ▼
                    Spring AI
                         │
                  Deserialize/map
                         │
                         ▼
              TicketRequest object
                         │
            ┌────────────┼────────────┐
            ▼            ▼            ▼
          issue        reason       device
            │            │            │
            ▼            ▼            ▼
       "Laptop       "Dropped      "Dell
        broke"        it"          laptop"
                         │
                         │
              + ToolContext
                         │
                         ▼
                    createTicket()
                         │
                         ▼
                    Service
                         │
                         ▼
                   Repository
                         │
                         ▼
                     Database
```

## The most important sentence

**`.user(message)` only gives the natural-language message to the LLM. The LLM decides how that message maps to the parameters of the selected `@Tool`; it generates structured tool-call arguments, and Spring AI deserializes those arguments into your `TicketRequest`.**

So if tomorrow you change:

```java
TicketRequest(String issue)
```

to:

```java
TicketRequest(
    String issue,
    String reason,
    String device,
    String priority
)
```

you are essentially telling the model:

> "When you call this tool, the input has these four pieces of structured data."

The **quality of the mapping** then depends heavily on your tool descriptions, parameter descriptions, model, and instructions.
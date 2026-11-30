---
notion_page_id: 3f5db6aa-17a8-8130-a492-e01174bd0dc6
---
Yes — your example is a classic **AI agent/tool-calling flow**. The important thing is to separate **what the LLM decides** from **what your Java code actually executes**.

One correction first: in current Spring AI, `ToolContext` is supplied separately using `.toolContext(...)`; it is **not** extracted from the HTTP header automatically. The context is application-provided data that Spring AI passes directly to the tool and does **not send to the model**. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

---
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
  
@Entity  
@Getter  
@Setter  
@Builder  
@NoArgsConstructor  
@AllArgsConstructor  
@Table (name = "helpdesk_tickets")  
public class HelpDeskTicket {  
    @Id  
    @GeneratedValue (strategy = GenerationType.IDENTITY)  
    private Long          id;  
    private String username;  
    private String issue;  
    private String status; // e.g., OPEN, IN_PROGRESS, CLOSED  
    private LocalDateTime createdAt;  
    private LocalDateTime eta;  
    }
```


```java
public record TicketRequest(String issue) {  
}



%%repo%%


  
public interface HelpDeskTicketRepository extends JpaRepository < HelpDeskTicket, Long> {  
    List <HelpDeskTicket> findByUsername(String username);  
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
# 1. Your complete controller should look roughly like this

You showed:

```java
public ResponseEntity<String> helpDesk(
        @RequestHeader("username") String username,
        @RequestParam("message") String message) {

    String answer = chatClient.prompt()
            .user(message)
            .tools(helpDeskTools)
            .toolContext(Map.of("username", username))
            .call()
            .content();

    return ResponseEntity.ok(answer);
}
```

The important addition is:

```java
.toolContext(Map.of("username", username))
```

That is what connects:

```text
HTTP Header
    ↓
username
    ↓
ToolContext
    ↓
createTicket(...)
```

---

# 2. What happens when the user sends the request?

Suppose the HTTP request is:

```http
GET /help-desk?message=I have a problem with my laptop
username=naba
```

Your controller receives:

```java
username = "naba"
message  = "I have a problem with my laptop"
```

Then:

```java
chatClient.prompt()
```

starts constructing the AI request.

Then:

```java
.user(message)
```

creates the user message:

```text
USER:
I have a problem with my laptop
```

Then:

```java
.tools(helpDeskTools)
```

tells Spring AI:

> These are the tools that the LLM is allowed to use.

Spring AI converts your `@Tool` methods into tool definitions that the model can understand. The model sees things such as the tool name, description, and input schema. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

Then:

```java
.toolContext(Map.of("username", username))
```

stores:

```text
username → "naba"
```

as tool context.

**This value is not sent to the LLM.** It is kept for tool execution. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

---

# 3. What does the LLM actually see?

Suppose `helpDeskTools` contains:

```java
@Tool(
    name = "getTicketsByUsername",
    description = "Get all support tickets for a user"
)
List<HelpDeskTicket> getTicketsByUsername(...)
```

and:

```java
@Tool(
    name = "createTicket",
    description = "Create the Support Ticket"
)
String createTicket(...)
```

The model receives the **tool definitions**.

Conceptually:

```text
Available tools:

1. getTicketsByUsername
   Description:
   Get all support tickets for a user

2. createTicket
   Description:
   Create the Support Ticket

User:
"I have a problem with my laptop"
```

The model can then reason:

> "This sounds like a support issue. I should check whether this user already has tickets."

So the model might request:

```text
Call getTicketsByUsername
```

---

# 4. This is where the magic happens

The LLM does **not** directly call:

```java
service.getTicketsByUsername(username)
```

Instead, it generates a **tool call request**.

Conceptually:

```json
{
  "name": "getTicketsByUsername",
  "arguments": {
    ...
  }
}
```

Spring AI receives that tool call and executes the corresponding Java tool method. Spring AI's tool-calling machinery handles this round trip automatically when using `ChatClient`. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

So:

```text
                 LLM
                  │
                  │ "Call getTicketsByUsername"
                  ▼
            Spring AI
                  │
                  ▼
        Java Tool Method
                  │
                  ▼
       HelpDeskService
                  │
                  ▼
    helpDeskTicketRepository
```

---

# 5. Your `getTicketsByUsername()` tool

You haven't shown the tool annotation for it, but it would be something like:

```java
@Tool(
    name = "getTicketsByUsername",
    description = "Get all support tickets created by the current user"
)
List<HelpDeskTicket> getTicketsByUsername(
        ToolContext toolContext) {

    String username =
        (String) toolContext.getContext().get("username");

    return service.getTicketsByUsername(username);
}
```

Then:

```java
public List<HelpDeskTicket> getTicketsByUsername(String username) {
    return helpDeskTicketRepository.findByUsername(username);
}
```

So the actual execution is:

```text
Tool
 │
 │ username from ToolContext
 ▼
service.getTicketsByUsername("naba")
 │
 ▼
Repository
 │
 ▼
SELECT ... WHERE username = 'naba'
 │
 ▼
List<HelpDeskTicket>
```

---

# 6. Where does `username` come from?

This is the part you specifically asked about.

You have:

```java
@RequestHeader("username") String username
```

Suppose:

```text
username = "naba"
```

Then your controller does:

```java
.toolContext(
    Map.of("username", username)
)
```

So Spring AI receives:

```java
{
    "username": "naba"
}
```

Then when the tool is executed:

```java
ToolContext toolContext
```

contains that map.

Therefore:

```java
toolContext.getContext()
```

returns approximately:

```java
{
    "username": "naba"
}
```

and:

```java
toolContext.getContext().get("username")
```

returns:

```text
"naba"
```

So:

```java
String username =
    (String) toolContext.getContext().get("username");
```

gives:

```text
username = "naba"
```

The important security/design point is that this username travels **from your application to the tool**, not through the LLM. Spring AI specifically documents `ToolContext` as non-model data for things such as user IDs, tenant IDs, and request-scoped data. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

---

# 7. Now suppose there are NO tickets

Your service returns:

```java
[]
```

So the tool returns something like:

```text
No support tickets found for user naba.
```

That result is then given back to the LLM.

Conceptually:

```text
User
 │
 │ "My laptop is not working"
 ▼
LLM
 │
 │ call getTicketsByUsername
 ▼
Tool
 │
 ▼
Service
 │
 ▼
Database
 │
 ▼
[]
 │
 ▼
Tool result
 │
 ▼
LLM
```

Now the LLM has new information:

```text
There are no existing tickets.
```

Based on your system instructions and the user's original request, it might respond:

> "I couldn't find an existing support ticket. Would you like me to create one?"

---

# 8. Then the user says YES

Suppose the user sends another request:

```http
GET /help-desk?message=Yes, create a ticket for my laptop problem
username=naba
```

The same process happens again.

The LLM sees:

```text
USER:
Yes, create a ticket for my laptop problem
```

and has access to:

```text
createTicket
```

It decides:

```text
Call createTicket
```

---

# 9. Now how does `TicketRequest` get created?

This is another very important part.

You have:

```java
public record TicketRequest(String issue) {
}
```

and:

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

    ToolContext toolContext) {
```

The model doesn't literally create a Java object.

It generates **structured tool-call arguments**, conceptually:

```json
{
    "issue": "Laptop is not working"
}
```

Spring AI knows that your tool expects:

```java
TicketRequest
```

and uses the tool's generated input schema to describe the expected structure to the model. `@ToolParam` provides parameter information, while Spring AI generates the tool schema from the method signature. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

Conceptually:

```text
LLM

Tool: createTicket

Expected input:
TicketRequest
    └── issue : String

          ↓

{
    "issue": "Laptop is not working"
}

          ↓

Spring AI

          ↓

TicketRequest(
    issue = "Laptop is not working"
)
```

So your method receives:

```java
ticketRequest.issue()
```

as:

```text
"Laptop is not working"
```

---

# 10. Then your `createTicket()` runs

Now you have:

```java
String username =
    (String) toolContext.getContext().get("username");
```

Result:

```text
username = "naba"
```

And:

```java
ticketRequest.issue()
```

Result:

```text
"Laptop is not working"
```

So you effectively have:

```text
username = "naba"

issue = "Laptop is not working"
```

Then:

```java
HelpDeskTicket savedTicket =
        service.createTicket(ticketRequest, username);
```

calls:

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

So the object becomes approximately:

```text
HelpDeskTicket
────────────────────────────
issue     = "Laptop is not working"
username  = "naba"
status    = "OPEN"
createdAt = 2026-09-26 ...
eta       = 2026-10-03 ...
```

Then:

```java
helpDeskTicketRepository.save(ticket);
```

stores it in your database.

---

# 11. The complete flow

Now put everything together.

```text
                  HTTP REQUEST
                       │
                       │
          username = "naba"
          message = "Laptop problem"
                       │
                       ▼
              HelpDeskController
                       │
                       │
                       ▼
              chatClient.prompt()
                       │
            ┌──────────┴───────────┐
            │                      │
            ▼                      ▼
       .user(message)        .tools(helpDeskTools)
            │                      │
            │                      │
            │              Tool definitions
            │                      │
            └──────────┬───────────┘
                       │
                       ▼
              .toolContext(...)
                       │
                       │
              username = "naba"
                       │
                       ▼
                     LLM
                       │
                       │
             "I should check
              existing tickets"
                       │
                       ▼
          getTicketsByUsername()
                       │
                       ▼
                 Tool Method
                       │
                       │ ToolContext
                       ▼
                    "naba"
                       │
                       ▼
          service.getTicketsByUsername()
                       │
                       ▼
                   Repository
                       │
                       ▼
                 Database
                       │
                       ▼
              Existing tickets?
                       │
              ┌────────┴────────┐
              │                 │
             YES                NO
              │                 │
              ▼                 ▼
          return them       return "none"
              │                 │
              └────────┬────────┘
                       ▼
                      LLM
                       │
                       ▼
             "Would you like me
              to create one?"
```

Then:

```text
User: "Yes"
      │
      ▼
     LLM
      │
      │ decides to call createTicket
      ▼
createTicket(TicketRequest, ToolContext)
      │
      ├───────────────┐
      │               │
      ▼               ▼
TicketRequest     ToolContext
      │               │
      │               ▼
      │          username = "naba"
      │
      ▼
issue = "Laptop problem"
      │
      └───────────────┐
                      ▼
             service.createTicket()
                      │
                      ▼
              HelpDeskTicket
                      │
                      ▼
                Repository
                      │
                      ▼
                   Database
                      │
                      ▼
              Ticket #123 created
                      │
                      ▼
                     LLM
                      │
                      ▼
          "Ticket #123 created
           successfully..."
```

---

# 12. One subtle but VERY important point

The LLM does **not inherently know**:

```text
"First call getTicketsByUsername,
then if there are no tickets ask the user,
then if user says yes call createTicket."
```

That behavior must come from the **instructions/design of your application**.

For example, you might give the model a system instruction such as:

```text
You are a help desk assistant.

When a user reports a support issue:
1. Check for existing tickets for the current user.
2. If an existing ticket is found, explain the existing ticket.
3. If no ticket exists, ask the user whether they want to create one.
4. Only create a ticket after the user confirms.
5. Never create a ticket without user confirmation.
```

Then the model has the behavioral instructions plus the tools.

---

# 13. Very important: `username` vs `TicketRequest`

These two values arrive through **different mechanisms**.

### `username`

Comes from your application:

```text
HTTP Header
    ↓
@RequestHeader
    ↓
toolContext(...)
    ↓
ToolContext
    ↓
createTicket()
```

### `TicketRequest`

Comes from the **LLM's tool-call arguments**:

```text
User message
    ↓
LLM understands issue
    ↓
Tool call
    ↓
JSON arguments
    ↓
Spring AI conversion
    ↓
TicketRequest
    ↓
createTicket()
```

So:

```java
createTicket(
    TicketRequest ticketRequest,
    ToolContext toolContext
)
```

is effectively receiving:

```text
                 createTicket()
                       │
             ┌─────────┴─────────┐
             │                   │
             ▼                   ▼
      TicketRequest          ToolContext
             │                   │
             │                   │
             ▼                   ▼
        From the LLM        From your app
             │                   │
             ▼                   ▼
       issue="Laptop"       username="naba"
```

That's the core concept behind this example.

### And one more thing

Your exact example may be from an older Spring AI version. In current Spring AI documentation, the recommended syntax is:

```java
chatClient.prompt()
    .user(message)
    .tools(helpDeskTools)
    .toolContext(Map.of("username", username))
    .call()
    .content();
```

rather than putting context inside `.tools(...)`. ([Home](https://docs.spring.io/spring-ai/reference/api/tools.html?utm_source=chatgpt.com "Tool Calling :: Spring AI Reference"))

This distinction is worth remembering for your Spring AI learning:

> **Tools tell the LLM what it can do. Tool arguments come from the LLM. `ToolContext` carries trusted application/request data directly to the tool.**
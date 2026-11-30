---
notion_page_id: 3f5db6aa-17a8-81c9-a7fd-c43041ccb9e4
---
```java
  
@Configuration  
public class TimeChatClientConfig {  
    @Bean("timeChatClient")  
    public ChatClient chatClient(ChatClient.Builder chatClientBuilder,  
          ChatMemory chatMemory, TimeTools timeTools) {  
       Advisor loggerAdvisor = new SimpleLoggerAdvisor();  
       Advisor tokenUsageAdvisor = new TokenUsageAuditAdvisor();  
       Advisor memoryAdvisor = MessageChatMemoryAdvisor.builder(chatMemory).build();  
       return chatClientBuilder  
             .defaultTools(timeTools)  
             .defaultAdvisors(List.of(loggerAdvisor, memoryAdvisor,tokenUsageAdvisor))  
             .build();  
    }  
}
```

```java
  
@Component  
public class TimeTools {  
    private static final Logger LOGGER = LoggerFactory.getLogger(TimeTools.class);  
    @Tool (name="getCurrentLocalTime", description = "Get the current time in the user's timezone")  
    String getCurrentLocalTime() {  
       LOGGER.info("Returning the current time in the user's timezone");  
       return LocalTime.now().toString();  
    }  
    @Tool(name = "getCurrentTime",  
          description = "Get the current time in the specified time zone.")  
    public String getCurrentTime(@ToolParam (  
          description = "Value representing the time zone") String timeZone) {  
       LOGGER.info("Returning the current time in the timezone {}", timeZone);  
       return LocalTime.now( ZoneId.of(timeZone)).toString();  
    }  
}
```


```java
@RestController  
@RequestMapping ("/api/tools")  
public class TimeController {  
    private final ChatClient chatClient;  
    public TimeController(@Qualifier ("timeChatClient") ChatClient chatClient) {  
       this.chatClient = chatClient;  
    }  
    @GetMapping ("/local-time")  
    public ResponseEntity<String> localTime(@RequestHeader ("username") String username,  
          @RequestParam ("message") String message) {  
       String answer = chatClient.prompt()  
             .advisors(a -> a.param(CONVERSATION_ID, username))  
             .user(message)  
             .call().content();  
       return ResponseEntity.ok(answer);  
    }  
}
```


The LLM decides which method to execute by evaluating the **user's prompt** against the **descriptions and parameter schemas** defined in your `@Tool` and `@ToolParam` annotations.

  

Here is specifically when each method will trigger:

  

### 1. `getCurrentLocalTime()`

**Tool Schema Sent to LLM:**

  

- **Name:** `getCurrentLocalTime`
    
      
    
- **Description:** `"Get the current time in the user's timezone"`
    
      
    
- **Required Parameters:** None
    
      
    

#### When it Executes:

It executes when the user asks for the **current, immediate local time without specifying a location or target timezone**. The LLM recognizes that no extra inputs are needed.

  

#### Example User Prompts:

- _"What time is it right now?"_
    
      
    
- _"What is the local time?"_
    
      
    
- _"Can you give me the current time?"_
    
      
    
- _"Tell me what time it is."_
    
      
    

### 2. `getCurrentTime(String timeZone)`

**Tool Schema Sent to LLM:**

  

- **Name:** `getCurrentTime`
    
      
    
- **Description:** `"Get the current time in the specified time zone."`
    
      
    
- **Required Parameters:** `timeZone` (Description: `"Value representing the time zone"`)
    
      
    

#### When it Executes:

It executes when the user explicitly asks for the time in a **specific city, country, or timezone**.

  

The LLM will parse the user's location from the prompt, convert it to an IANA time zone identifier (e.g., `America/New_York`, `Asia/Tokyo`, `Europe/London`), and inject that string into the `timeZone` parameter before calling the method.

#### Example User Prompts & LLM Mappings:

|**User Prompt**|**LLM Extracted Parameter**|
|---|---|
|_"What time is it in Tokyo?"_|`timeZone = "Asia/Tokyo"`|
|_"What is the current time in London?"_|`timeZone = "Europe/London"`|
|_"Tell me the time in EST timezone."_|`timeZone = "America/New_York"`|
|_"What time is it in India?"_|`timeZone = "Asia/Kolkata"`|

### Summary Table

|**User Prompt Intent**|**Method Called**|**Reason**|
|---|---|---|
|General / Local time inquiry|`getCurrentLocalTime()`|No arguments are present or required in prompt.|
|Specific location / Timezone inquiry|`getCurrentTime(timeZone)`|Prompts contain a geographical context that fills the `@ToolParam` argument.|
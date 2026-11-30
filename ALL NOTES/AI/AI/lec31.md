---
notion_page_id: 3f5db6aa-17a8-81e6-8ae2-d35afe640e79
---
In Spring AI (and AI tool-calling frameworks in general), **`returnDirect = true`** tells the framework to **immediately return the result of the Java tool execution to the client/caller, skipping the second LLM call.**

  

To understand why this is useful, it helps to look at the default two-pass execution loop vs. the direct execution path.

  

## Default Behavior (`returnDirect = false`)

By default, tool execution follows a **two-step loop**:

  

```
[User Request] ──► [LLM Pass 1] ──► Generates Tool Call JSON
                                            │
                                            ▼
[User Response] ◄── [LLM Pass 2] ◄── [Java Tool Executes]
(Formatted Text)    (Summarizes)      (Returns Raw Data)
```

1. **User asks:** _"What is order 12345 status?"_
    
      
    
2. **LLM Pass 1:** Returns a request to call `getOrderStatus("12345")`.
    
      
    
3. **Spring AI:** Executes your `@Tool` method, which returns raw data: `"IN_TRANSIT, ETA 2 days"`.
    
      
    
4. **LLM Pass 2:** Spring AI sends `"IN_TRANSIT, ETA 2 days"` back to the LLM. The LLM converts it into conversational text: _"Your order #12345 is currently in transit and is expected to arrive in 2 days."_
    
      
    
5. **Client receives:** The conversational text string.
    
      
    

## Behavior with `returnDirect = true`

When you set `@Tool(returnDirect = true)`, Spring AI **bypasses LLM Pass 2**:

  

```
[User Request] ──► [LLM Pass 1] ──► Generates Tool Call JSON
                                            │
                                            ▼
[Client Receives Raw Data Directly] ◄── [Java Tool Executes]
```

1. **User asks:** _"What is order 12345 status?"_
    
      
    
2. **LLM Pass 1:** Returns a request to call `getOrderStatus("12345")`.
    
      
    
3. **Spring AI:** Executes your `@Tool` method, which returns `"IN_TRANSIT, ETA 2 days"`.
    
      
    
4. **Spring AI short-circuits:** It immediately returns `"IN_TRANSIT, ETA 2 days"` directly to your `chatClient.call().content()` (or raw object). It **does not** send the result back to the LLM.
    

## Code Example

Java

```java
@Component
public class ReportTools {

    @Tool(
        name = "generatePdfReport", 
        description = "Generates a PDF report for a given user ID and returns the download URL",
        returnDirect = true // <--- Direct return enabled
    )
    public String generatePdfReport(String userId) {
        // Java logic to generate PDF
        String pdfUrl = "https://api.example.com/reports/user-999.pdf";
        
        // This exact string is returned immediately to the REST controller response
        return pdfUrl; 
    }
}
```

## When to Use `returnDirect = true`

|**Use Case**|**Why Use returnDirect = true**|
|---|---|
|**Data / API Wrappers**|You want raw structured JSON, URLs, or specific domain objects returned straight to your frontend without the LLM rewording or reformatting them.|
|**Latency Optimization**|Cuts response time in half by eliminating the second round-trip HTTP call to the LLM/Ollama model.|
|**Token & Cost Savings**|Avoids sending the tool output back into the LLM context, saving input/output tokens.|
|**Action Confirmation UI**|When executing critical actions (e.g., `cancelSubscription()`), you want exact programmatic return codes or boolean statuses returned to the calling application.|

## Summary Comparison

|**Setting**|**Second LLM Pass?**|**Client Receives**|**Best Used For**|
|---|---|---|---|
|`returnDirect = false` _(Default)_|**Yes**|Conversational summary formatted by LLM|Customer support chat, answering questions, natural language summaries|
|`returnDirect = true`|**No**|Exact, unedited return value of the Java `@Tool` method|File downloads, raw JSON payloads, high-performance APIs, strict data UI components|
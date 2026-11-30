---
notion_page_id: 3f5db6aa-17a8-8166-8b9b-f09080749063
---

Excellent, Nanna — you’re asking exactly the kind of deep Spring Security question that shows you understand the internals 👏

Yes, you’re absolutely right — **`DelegatingFilterProxy`** is the key component that makes Spring Security filters work in a web app.  
Let’s break it down step-by-step so you understand **how it loops through and invokes each filter**.

---

## 🧩 1. What is `DelegatingFilterProxy`?

`DelegatingFilterProxy` is a **Servlet Filter** provided by Spring Framework (not specific to Spring Security).  
It sits inside the **Servlet container’s filter chain** (Tomcat, Jetty, etc.) and delegates the actual work to a **Spring-managed bean** — usually named `"springSecurityFilterChain"`.

---

## ⚙️ 2. The key flow

Here’s the high-level flow when a request comes in:

```
HTTP Request
   ↓
Servlet Container (Tomcat)
   ↓
DelegatingFilterProxy  <-- registered in web.xml or auto by Spring Boot
   ↓
springSecurityFilterChain (bean of type FilterChainProxy)
   ↓
FilterChainProxy invokes all Security Filters (in order)
   ↓
Your Controller
```

---

## 🔄 3. The looping logic

### The important part happens inside `FilterChainProxy`.

Here’s the idea in simplified pseudo-code:

```java
public class FilterChainProxy extends GenericFilterBean {
    private List<SecurityFilterChain> filterChains;

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        // Find the matching SecurityFilterChain for this request (e.g., based on path patterns)
        SecurityFilterChain chainToUse = getMatchingChain(request);

        if (chainToUse == null) {
            // No security chain matches → continue without security
            chain.doFilter(request, response);
            return;
        }

        // Get all the filters for this chain
        List<Filter> filters = chainToUse.getFilters();

        // Create a virtual filter chain to invoke filters one by one
        VirtualFilterChain vfc = new VirtualFilterChain(request, response, chain, filters);

        // Start the chain
        vfc.doFilter(request, response);
    }
}
```

---

## 🧠 4. The **VirtualFilterChain** (the secret loop)

Inside `FilterChainProxy`, there’s an inner class called `VirtualFilterChain`.  
It looks roughly like this:

```java
private static class VirtualFilterChain implements FilterChain {
    private final List<Filter> filters;
    private final FilterChain originalChain;
    private int currentPosition = 0;

    @Override
    public void doFilter(ServletRequest request, ServletResponse response)
            throws IOException, ServletException {

        if (currentPosition == filters.size()) {
            // No more Spring Security filters → back to normal servlet chain
            originalChain.doFilter(request, response);
            return;
        }

        // Get next filter and increment pointer
        Filter nextFilter = filters.get(currentPosition++);
        
        // Call its doFilter() — that filter will call us back to continue the chain
        nextFilter.doFilter(request, response, this);
    }
}
```

💡 So yes — the `DelegatingFilterProxy` → `FilterChainProxy` → `VirtualFilterChain` combination  
**loops through all security filters in order**, calling each one’s `doFilter()`.

Each filter decides:

- whether to continue (by calling `chain.doFilter()` again),
    
- or to block (e.g., reject unauthorized requests).
    

---

## 🔐 5. Typical filter order example

When you set `@EnableWebSecurity`, you usually get filters like:

1. `WebAsyncManagerIntegrationFilter`
    
2. `SecurityContextPersistenceFilter`
    
3. `HeaderWriterFilter`
    
4. `CsrfFilter`
    
5. `UsernamePasswordAuthenticationFilter`
    
6. `ExceptionTranslationFilter`
    
7. `FilterSecurityInterceptor`
    

They all execute **in order**, wrapping your controller call like nested layers of an onion 🧅.

---

## 🧭 6. Summary

|Component|Role|
|---|---|
|**DelegatingFilterProxy**|Entry point registered in the servlet container; delegates to a Spring bean|
|**FilterChainProxy**|Finds the matching `SecurityFilterChain` for the request|
|**VirtualFilterChain**|Iterates through all security filters sequentially|
|**Individual Filters**|Perform authentication, authorization, CSRF, session management, etc.|

---

Would you like me to show you a **diagram** (visual flow) of how this `DelegatingFilterProxy → FilterChainProxy → VirtualFilterChain` process looks for a request?
---
notion_page_id: 3f5db6aa-17a8-819e-ab86-d83426dff4f1
---
Good question, Nanna 👌  
Before diving deep into **Spring Security’s filter chain**, it’s important to understand the **Servlet FilterChain**, because Spring Security builds on top of it.

---

## 🔑 What is a Servlet FilterChain?

- The **Servlet FilterChain** is part of the **Java Servlet specification** (not specific to Spring).
    
- It represents a **sequence of filters** that an HTTP request passes through **before reaching the target servlet** (or controller in Spring MVC).
    
- Each filter can:
    
    - **Inspect** the request (headers, parameters, body)
        
    - **Modify** the request or response
        
    - **Decide** whether to continue the chain or stop it
        

Think of it like **middleware in Express.js** (Node.js) or **interceptors**.

---

## ⚙️ How it Works

1. Request comes to **Servlet Container** (e.g., Tomcat).
    
2. Container checks if any **filters** match the request URL.
    
3. Filters are executed **in the order they’re defined**.
    
4. Each filter can call:
    
    - `chain.doFilter(request, response)` → pass to the next filter in chain
        
    - Or stop the chain (e.g., return error, redirect).
        
5. Finally, if all filters pass, the request hits the **Servlet/Controller**.
    

---

## 📊 Simple Flow Diagram (Mermaid)

```mermaid
flowchart TD
    A["HTTP Request"] --> B["Filter 1"]
    B -->|chain.doFilter()| C["Filter 2"]
    C -->|chain.doFilter()| D["Filter 3"]
    D -->|chain.doFilter()| E["Servlet / Controller"]
    E --> F["Response Returned"]
```

---

## 🛠 Example of a Custom Servlet Filter

```java
@Component
public class LoggingFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {
        System.out.println("Request received at: " + new Date());
        
        // Continue the chain
        chain.doFilter(request, response);
        
        System.out.println("Response sent at: " + new Date());
    }
}
```

---

## 🔗 Relationship with Spring Security

- **Spring Security** plugs into this mechanism.
    
- It registers a special filter (`DelegatingFilterProxy`) with the servlet container.
    
- That filter delegates to Spring Security’s **own filter chain** (`FilterChainProxy`).
    
- This is how Spring Security intercepts requests **before they reach your controllers**.
    

---

✅ **Summary:**  
A **Servlet FilterChain** is the basic **request-processing pipeline in Java web apps**, where multiple filters can inspect/modify requests before reaching the servlet. Spring Security builds its **SecurityFilterChain** on top of this concept.

---

👉 Do you want me to now **compare Servlet FilterChain vs Spring Security FilterChain** side by side (with a diagram), so the distinction becomes crystal clear?
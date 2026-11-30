---
notion_page_id: 3f5db6aa-17a8-8167-b8df-c1203b7c1c58
---

A **filter** in a Java web application (using **Servlet API**) is executed **before** the **DispatcherServlet** because of the way the **servlet container** processes HTTP requests. Here’s why:

---

### **1️⃣ Request Processing Flow in a Java Web App**

When a request comes in, the **servlet container** (like Tomcat) processes it in the following order:

1. **Filters** (Pre-processing phase)
    - Filters intercept the request **before it reaches the DispatcherServlet**.
    - Used for **authentication, logging, compression, CORS, etc.**
2. **DispatcherServlet** (Main request handler)
    - The **DispatcherServlet** is part of Spring MVC and handles routing to controllers.
3. **Controllers / Servlets**
    - The request is processed by a Spring MVC **controller (@RestController, @Controller)** or a servlet.
4. **Response Processing (Post-processing phase)**
    - The response passes through filters again (**post-processing**).
5. **Response Sent to Client**

---

### **2️⃣ Why is a Filter Executed Before DispatcherServlet?**

✔️ **Servlet Filters are part of the Servlet API, and they wrap around all servlet requests**  
✔️ **Filters are registered at the container level (Tomcat, Jetty, etc.), while DispatcherServlet is a specific Spring component**  
✔️ **Filters allow pre-processing before the request reaches Spring MVC**

---

### **3️⃣ Example of a Filter Executing Before DispatcherServlet**

```java
@WebFilter("/*")  // This applies to all requests
public class MyFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) 
            throws IOException, ServletException {
        System.out.println("Before DispatcherServlet: Filter executing...");
        chain.doFilter(request, response); // Continue to DispatcherServlet
        System.out.println("After DispatcherServlet: Filter post-processing...");
    }
}
```

🔹 **Before** `chain.doFilter(request, response)`: The filter runs **before** the request reaches **DispatcherServlet**.  
🔹 **After** `chain.doFilter(request, response)`: The filter runs **after** the response is generated.

---

### **4️⃣ How Filters and DispatcherServlet Work Together**

- A **filter** (like `CharacterEncodingFilter`, `CorsFilter`, `SecurityFilter`) can be used to modify or validate requests **before they reach the DispatcherServlet**.
- **Spring Security** uses filters for authentication and authorization **before** the request reaches controllers.
- The **DispatcherServlet** then processes the request **after all filters** are applied.

---

### **5️⃣ DispatcherServlet vs Filters: Who Registers Them?**

|Component|Registered By|Execution Order|
|---|---|---|
|**Filters**|Servlet Container (Tomcat, Jetty)|**Before DispatcherServlet**|
|**DispatcherServlet**|Spring Framework|**After Filters**|

---

### **🔹 Conclusion**

Filters execute **before** the `DispatcherServlet` because they are **part of the servlet container's request lifecycle**. They allow pre-processing, security checks, logging, and request modifications **before Spring MVC handles the request**.

 🚀

Yes, in **Spring Boot**, there are several **predefined (built-in) filters** that execute **before** the `DispatcherServlet`. These filters are part of the **Spring Boot filter chain** and are managed by the **servlet container (e.g., Tomcat, Jetty)**.

---

### **🔹 Predefined Filters That Run Before DispatcherServlet**

Here are some important predefined filters in Spring Boot:

1️⃣ **`CharacterEncodingFilter`** – Ensures request/response encoding (UTF-8).  
2️⃣ **`HiddenHttpMethodFilter`** – Allows HTTP methods like `PUT`, `DELETE` in forms.  
3️⃣ **`CorsFilter`** – Handles Cross-Origin Resource Sharing (CORS).  
4️⃣ **`HttpPutFormContentFilter`** – Converts `PUT` requests to `application/x-www-form-urlencoded`.  
5️⃣ **`RequestContextFilter`** – Manages request attributes across different Spring components.  
6️⃣ **`SecurityFilterChain` (Spring Security)** – Applies authentication & authorization rules **before** request reaches DispatcherServlet.

### **🔹 Why Do These Filters Run Before DispatcherServlet?**

✔ **Filters are part of the Servlet API** – They wrap around all requests and responses.  
✔ **Spring Boot registers these filters automatically** in the servlet container.  
✔ **Filters are executed in order**, based on their `@Order` annotation or `FilterRegistrationBean` priority.

### **🔹 How to View All Filters in Spring Boot?**

You can see the list of all registered filters in Spring Boot by enabling **debug mode**:

properties

CopyEdit

`logging.level.org.springframework.web.filter=DEBUG`

This will log all filters **executed before DispatcherServlet**.

### **🔹 `OncePerRequestFilter` in Spring Boot**

`OncePerRequestFilter` is a **special type of filter** provided by **Spring** that ensures a filter is executed **only once per request**, even if the request goes through multiple dispatches (like `FORWARD`, `INCLUDE`, `ERROR`).

It is useful when you **don't** want your filter to be executed multiple times during a single request lifecycle.

---

### **🔹 Why Use `OncePerRequestFilter`?**

✔ Prevents duplicate execution of a filter during internal request dispatching.  
✔ Ensures consistency when handling security, logging, or request modifications.  
✔ Helps avoid unnecessary performance overhead caused by multiple executions.

---

### **🔹 Example: Custom Logging Filter using `OncePerRequestFilter`**

```java
@Component
public class CustomLoggingFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        
        System.out.println("CustomLoggingFilter - Before processing request: " + request.getRequestURI());

        // Continue to the next filter or DispatcherServlet
        filterChain.doFilter(request, response);

        System.out.println("CustomLoggingFilter - After processing request: " + request.getRequestURI());
    }
}
```

---

### **🔹 How is `OncePerRequestFilter` Different from a Normal `Filter`?**

|Feature|`OncePerRequestFilter`|Normal `Filter` (`Filter` interface)|
|---|---|---|
|Execution Frequency|**Only once per request**|**May execute multiple times**|
|Handles Internal Dispatches|✅ Yes (Prevents duplicate execution)|❌ No|
|Best for|Logging, security, request modifications|Generic filtering|
|Used in Spring Boot?|✅ Yes (Preferred)|✅ Yes|

---

### **🔹 When to Use `OncePerRequestFilter`?**

🔹 When you need to **log requests** but don't want duplicate log entries.  
🔹 When implementing **CORS, authentication, or security** filtering logic.  
🔹 When handling **global request modifications** (e.g., setting attributes).

---

### **🔹 Spring Security Uses `OncePerRequestFilter`**

Spring Security’s **authentication and authorization filters** extend `OncePerRequestFilter`, ensuring security logic runs **only once per request**.

Example: `UsernamePasswordAuthenticationFilter`

```java
public class CustomSecurityFilter extends OncePerRequestFilter {
    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        
        System.out.println("Security Check for: " + request.getRequestURI());
        
        // Custom security logic here...
        
        filterChain.doFilter(request, response);
    }
}
```

---

### **🔹 Summary**

✔ `OncePerRequestFilter` ensures that a filter runs **only once per request**, avoiding duplicate executions.  
✔ It is useful for **logging, security, CORS, and global request handling**.  
✔ Spring Security uses it to **prevent multiple authentication checks** per request.  
✔ It extends `GenericFilterBean` and can be easily **added as a Spring `@Component`**.

Would you like an example with a real-world scenario, like JWT authentication? 🚀
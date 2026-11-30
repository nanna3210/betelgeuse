---
notion_page_id: 3f5db6aa-17a8-81b8-9879-d0e6b1d8cd89
---
Great catch, Nanna 🙌 — those filters like **`CharacterEncodingFilter`**, **`ForwardedHeaderFilter`**, etc. are part of **Spring’s web infrastructure**, not just Spring Security. They plug into the **Servlet FilterChain** and provide extra functionality. Let me explain the common ones 👇

---

## 🌐 Common Spring Web Filters (outside Spring Security)

### 1️⃣ **CharacterEncodingFilter**

- Ensures all requests/responses use a consistent character encoding (usually `UTF-8`).
    
- Prevents issues with special characters (like `é`, `₹`, emojis).
    
- Example:
    
    ```java
    CharacterEncodingFilter filter = new CharacterEncodingFilter();
    filter.setEncoding("UTF-8");
    filter.setForceEncoding(true);
    ```
    

---

### 2️⃣ **ForwardedHeaderFilter**

- Handles `X-Forwarded-*` headers (like `X-Forwarded-For`, `X-Forwarded-Proto`) that proxies/load balancers add.
    
- Ensures your app knows the **original client IP** and protocol (HTTP vs HTTPS).
    
- Useful when running behind Nginx, API Gateway, or Kubernetes Ingress.
    

---

### 3️⃣ **CorsFilter**

- Handles **Cross-Origin Resource Sharing (CORS)** rules.
    
- Allows or blocks requests from other domains (e.g., frontend Angular app calling backend microservice).
    
- Example: allow `http://localhost:4200` to call `http://localhost:8080`.
    

---

### 4️⃣ **HiddenHttpMethodFilter**

- Allows browsers (which only support GET/POST) to simulate other HTTP methods like PUT/DELETE.
    
- It looks for a hidden form field named `_method`.
    
- Example:
    
    ```html
    <form method="post">
        <input type="hidden" name="_method" value="delete"/>
    </form>
    ```
    

---

### 5️⃣ **HttpPutFormContentFilter**

- Converts `application/x-www-form-urlencoded` data in a **PUT request** into request parameters, so Spring MVC can handle them like normal POST forms.
    

---

### 6️⃣ **RequestContextFilter**

- Binds the HTTP request to the current thread, making request attributes available throughout processing (via `RequestContextHolder`).
    
- Useful for Spring MVC views, logging, etc.
    

---

### 7️⃣ **ShallowEtagHeaderFilter**

- Adds **ETag HTTP headers** to responses to improve caching.
    
- If the client already has the latest version, it avoids sending the whole response again.
    

---

## 📊 Where They Sit

These filters typically sit **before controllers** in the **Servlet FilterChain**, just like Spring Security filters.  
They are registered automatically by Spring Boot if you add certain dependencies or configure them.

---

✅ **Summary in one line:**  
Filters like `CharacterEncodingFilter`, `ForwardedHeaderFilter`, `CorsFilter`, etc. are **Servlet filters provided by Spring Web** to handle cross-cutting concerns (encoding, headers, methods, caching) before requests reach your controllers.

---

👉 Nanna, do you want me to also create a **Mermaid diagram showing how these “infrastructure filters” sit alongside Spring Security filters** inside the same chain?
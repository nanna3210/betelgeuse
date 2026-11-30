---
notion_page_id: 3f5db6aa-17a8-81f0-a8c6-cef4bf419771
---
Perfect, Nanna 👍 — let’s diagram the **Spring MVC request flow** (from the moment a client sends a request until it reaches your controller) and then break it down step-by-step.

---

### 🧩 **Mermaid Diagram – Spring MVC Request Lifecycle**

```mermaid
flowchart TD
    A1[Step 1: Client Request] --> B2[Step 2: Servlet Container]
    B2 --> C3[Step 3: Filters]
    C3 --> D4[Step 4: DispatcherServlet Front Controller]
    D4 --> E5[Step 5: Handler Mapping]
    E5 --> F6[Step 6: Interceptors preHandle]
    F6 --> G7[Step 7: Controller]
    G7 --> H8[Step 8: Service Layer]
    H8 --> I9[Step 9: Repository DAO Layer]
    I9 --> J10[Step 10: Response Data]
    J10 --> K11[Step 11: Interceptors postHandle]
    K11 --> L12[Step 12: View Resolver or JSON Serializer]
    L12 --> M13[Step 13: DispatcherServlet sends response]
    M13 --> N14[Step 14: Filters Response Phase]
    N14 --> O15[Step 15: Servlet Container sends Response to Client]


```

---

### ⚙️ **Step-by-Step Explanation**

#### 📨 1. **Client Request**

- A client (like Postman, browser, or Angular frontend) sends an HTTP request, e.g.,  
    `GET /api/bookings/1`.
    

---

#### 🧱 2. **Servlet Container (Tomcat, Jetty, etc.)**

- The request first lands in the **Servlet Container**, which manages the lifecycle of servlets (like `DispatcherServlet` in Spring).
    
- The container identifies which web application the request belongs to and routes it accordingly.
    

---

#### 🚦 3. **Filters**

- Before hitting Spring’s DispatcherServlet, all configured **Filters** are applied.  
    Examples:
    
    - `CharacterEncodingFilter`
        
    - `CorsFilter`
        
    - `SpringSecurityFilterChain`
        
- Filters can **modify the request/response**, **authenticate users**, or **block/allow access**.
    
- They are part of the **Servlet specification**, not specific to Spring.
    

---

#### 🧭 4. **DispatcherServlet (Front Controller)**

- This is the **core of Spring MVC**.
    
- It acts as a single entry point for all incoming requests.
    
- It delegates work to:
    
    - `HandlerMapping` (to find which controller to call)
        
    - `HandlerAdapter` (to actually invoke it)
        
    - `ViewResolver` (to prepare the response view)
        

---

#### 🗺️ 5. **Handler Mapping**

- Spring uses the URL and HTTP method to find the **correct controller method**.  
    Example:  
    `GET /bookings/1` → `BookingController.getBookingById(Long id)`
    

---

#### 🚧 6. **Interceptors (preHandle phase)**

- Interceptors are **Spring-specific** (unlike filters).
    
- They can run logic **before** the controller executes.  
    Example: logging, performance timing, or user validation.
    
- `preHandle()` → runs before controller
    
- `postHandle()` → runs after controller but before view
    
- `afterCompletion()` → runs after complete response is sent
    

---

#### 🧑‍💻 7. **Controller Layer**

- The controller method handles the request.
    
- It talks to **Service classes** to perform business logic.  
    Example:
    
    ```java
    @GetMapping("/bookings/{id}")
    public BookingResponse getBooking(@PathVariable Long id) {
        return bookingService.findBookingById(id);
    }
    ```
    

---

#### 🧩 8. **Service Layer**

- Contains **business logic** — validation, calculations, or transformations.
    
- It may call repositories or other microservices (via Feign, RestTemplate, etc.).
    

---

#### 🗃️ 9. **Repository / DAO Layer**

- Communicates with the **database** using JPA/Hibernate, JDBC, etc.
    
- Returns entity or DTO back to the service.
    

---

#### 🔁 10. **Response Building**

- The data flows back:
    
    - Repository → Service → Controller
        
- If REST API: Spring uses `HttpMessageConverter` to convert objects → JSON/XML.
    
- If MVC: ViewResolver resolves to `.jsp`, `.html`, or Thymeleaf template.
    

---

#### ⚙️ 11. **Interceptors (postHandle phase)**

- Run again **after** controller execution, can modify `ModelAndView` or response.
    

---

#### 🪄 12. **View Resolver / JSON Serializer**

- Converts model data to an appropriate output (View or JSON).
    
    - REST → JSON via `MappingJackson2HttpMessageConverter`
        
    - MVC → HTML via `ThymeleafViewResolver`, etc.
        

---

#### 🌀 13. **DispatcherServlet – Response Phase**

- Wraps up the response and sends it back through the filter chain.
    

---

#### 🚪 14. **Filters (Response Phase)**

- Filters can again inspect or modify the outgoing response (e.g., add headers).
    

---

#### 📤 15. **Servlet Container → Client**

- Finally, the container sends the HTTP response back to the client.
    

---

### 🧭 Quick Summary

|Layer|Who Controls It|Purpose|
|---|---|---|
|**Filters**|Servlet Container|Security, logging, CORS, etc.|
|**DispatcherServlet**|Spring|Central routing hub|
|**HandlerMapping**|Spring|Finds correct controller|
|**Interceptors**|Spring|Pre/post controller logic|
|**Controller**|You|Handle HTTP requests|
|**Service**|You|Business logic|
|**Repository**|You / JPA|Database access|
|**ViewResolver**|Spring|Converts model → response|

---

Would you like me to add **asynchronous flow** (like when using `@Async`, or reactive flow with WebFlux) in the same diagram next?
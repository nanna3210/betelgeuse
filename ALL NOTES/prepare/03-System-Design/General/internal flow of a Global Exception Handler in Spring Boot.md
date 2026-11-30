---
notion_page_id: 3f5db6aa-17a8-8169-b394-f14d5c197d6b
---
Perfect, Nav — let’s break down the **internal flow of a Global Exception Handler in Spring Boot / Spring Framework**. This will help you see exactly how exceptions bubble up and how Spring routes them to your handler.

---

## 🔑 What Is a Global Exception Handler?

- A **centralized mechanism** to catch exceptions thrown anywhere in your controllers or services.
- Implemented using `@ControllerAdvice` + `@ExceptionHandler`.
- Ensures consistent error responses (JSON, HTML, etc.) instead of scattered `try/catch`.

---

## 🟢 Internal Flow Step‑by‑Step

1. **Request enters DispatcherServlet**
    
    - Every HTTP request first goes through Spring’s `DispatcherServlet`.
2. **Controller executes**
    
    - DispatcherServlet routes the request to the mapped controller method.
    - If the method throws an exception → it propagates upward.
3. **Exception Resolution**
    
    - DispatcherServlet delegates to **HandlerExceptionResolver** chain.
    - Spring checks if any resolver can handle the exception.
4. **Global Exception Handler (`@ControllerAdvice`)**
    
    - If you’ve defined a `@ControllerAdvice` class with `@ExceptionHandler` methods, Spring finds the matching handler for the exception type.
    - Example:
        
        ```java
        @ControllerAdvice
        public class GlobalExceptionHandler {
            @ExceptionHandler(RuntimeException.class)
            public ResponseEntity<String> handleRuntime(RuntimeException ex) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                                     .body("Error: " + ex.getMessage());
            }
        }
        ```
        
5. **Response Construction**
    
    - The handler builds a `ResponseEntity` (or ModelAndView).
    - DispatcherServlet writes this back to the client.

---

## 📊 Flow Diagram (Conceptual)

```
Client Request
     ↓
DispatcherServlet
     ↓
Controller Method
     ↓ (Exception thrown)
HandlerExceptionResolver chain
     ↓
@ControllerAdvice → @ExceptionHandler
     ↓
Custom Error Response
     ↓
Client Response
```

---

## 🟡 Key Components

- **DispatcherServlet** → central request dispatcher.
- **HandlerExceptionResolver** → strategy interface for resolving exceptions.
- **ControllerAdvice** → annotation to define global exception handlers.
- **ExceptionHandler** → annotation to map specific exception types to handler methods.

---

## 🎯 Takeaway

- Global Exception Handler = centralized error handling.
- Flow: **Request → Controller → Exception → Resolver → Global Handler → Response**.
- Ensures consistent error responses across your application.

---

Would you like me to also show you the **WebFlux variant flow** (using `WebExceptionHandler` instead of `@ControllerAdvice`), since you’ve explored reactive Spring before? That way you’ll see both MVC and reactive exception handling side by side.
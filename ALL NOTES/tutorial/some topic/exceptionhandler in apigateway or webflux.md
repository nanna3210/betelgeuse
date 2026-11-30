---
notion_page_id: 3f5db6aa-17a8-81ee-9653-f13659acb762
---
In **Spring WebFlux**, exception handling is done using a **`WebExceptionHandler`**, which is the reactive equivalent of `@ControllerAdvice` + `@ExceptionHandler` in traditional Spring MVC. It lets you intercept exceptions at the WebFlux layer and return a custom reactive response.

---

## 🔑 Steps to Use `WebExceptionHandler`

1. **Implement the interface**
    
    ```java
    import org.springframework.web.server.WebExceptionHandler;
    import org.springframework.stereotype.Component;
    import org.springframework.core.annotation.Order;
    import org.springframework.http.HttpStatus;
    import org.springframework.http.server.reactive.ServerHttpResponse;
    import org.springframework.web.server.ServerWebExchange;
    import reactor.core.publisher.Mono;
    
    @Component
    @Order(-2) // ensure it runs before default handlers
    public class GlobalExceptionHandler implements WebExceptionHandler {
    
        @Override
        public Mono<Void> handle(ServerWebExchange exchange, Throwable ex) {
            ServerHttpResponse response = exchange.getResponse();
            response.setStatusCode(HttpStatus.INTERNAL_SERVER_ERROR);
    
            String errorMessage = "Error: " + ex.getMessage();
            byte[] bytes = errorMessage.getBytes();
    
            return response.writeWith(Mono.just(response.bufferFactory().wrap(bytes)));
        }
    }
    ```
    
    - `@Order(-2)` ensures your handler runs before Spring’s default one.
    - You can customize status codes and JSON error bodies.

---

2. **Return JSON error response**
    
    ```java
    @Override
    public Mono<Void> handle(ServerWebExchange exchange, Throwable ex) {
        ServerHttpResponse response = exchange.getResponse();
        response.setStatusCode(HttpStatus.BAD_REQUEST);
        response.getHeaders().add("Content-Type", "application/json");
    
        String body = "{\"error\":\"" + ex.getMessage() + "\"}";
        return response.writeWith(Mono.just(response.bufferFactory().wrap(body.getBytes())));
    }
    ```
    

---

3. **Differentiate Exceptions**
    
    ```java
    if (ex instanceof IllegalArgumentException) {
        response.setStatusCode(HttpStatus.BAD_REQUEST);
    } else if (ex instanceof SecurityException) {
        response.setStatusCode(HttpStatus.UNAUTHORIZED);
    } else {
        response.setStatusCode(HttpStatus.INTERNAL_SERVER_ERROR);
    }
    ```
    

---

## 📊 Why Use `WebExceptionHandler`

- Works at the **reactive pipeline level**.
- Handles exceptions globally without blocking.
- Useful for APIs built with **Spring WebFlux** where `@ControllerAdvice` is not enough.

---

## ✅ Summary

- Implement `WebExceptionHandler`.
- Customize status codes and response bodies.
- Use `@Order` to control precedence.
- Ideal for **global exception handling in reactive Spring Boot apps**.

---

Would you like me to also sketch a **Mermaid sequence diagram** showing the flow (Request → Controller → Exception thrown → WebExceptionHandler → Custom error response → Client) so you can visualize how the handler intercepts errors?
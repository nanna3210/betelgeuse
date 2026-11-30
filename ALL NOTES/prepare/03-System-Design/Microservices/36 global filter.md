---
notion_page_id: 3f5db6aa-17a8-81cb-bd5b-dbf9d0c3ed5e
---
In **Spring Cloud Gateway**, the `GlobalFilter` interface is used to implement **cross-cutting concerns** (logic that should run for _every_ request going through the gateway, regardless of the route).

---

### 📌 Definition

```java
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

public class CustomGlobalFilter implements GlobalFilter, Ordered {

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, Chain chain) {
        // Pre-filter logic (before request is routed)
        System.out.println("Request URI: " + exchange.getRequest().getURI());

        // Continue filter chain
        return chain.filter(exchange)
                .then(Mono.fromRunnable(() -> {
                    // Post-filter logic (after response is returned)
                    System.out.println("Response Status: " + exchange.getResponse().getStatusCode());
                }));
    }

    @Override
    public int getOrder() {
        return -1; // Priority: smaller = higher priority
    }
}
```

---

### 📌 Key Points

- **Interface**: `GlobalFilter`
    
    - Functional interface with a single method:
        
        ```java
        Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain);
        ```
        
- **Scope**: Applies to **all routes** in the Gateway.
    
- **Exchange object**: Provides request and response access (`ServerWebExchange`).
    
- **Chain**: You must call `chain.filter(exchange)` to pass the request down the chain.
    
- **Reactive**: Returns `Mono<Void>` because Spring Cloud Gateway is built on **WebFlux**.
    
- **Ordering**: Implement `Ordered` to control execution order.
    
    - Lower values = higher priority.
        
    - Example: `HIGHEST_PRECEDENCE` (-2147483648) to run first.
        

---

### 📌 Use Cases

- Logging requests and responses
    
- Authentication & Authorization checks
    
- Rate limiting
    
- Modifying headers (e.g., add trace IDs)
    
- Metrics collection
    

---

👉 Do you want me to draw a **Mermaid diagram** showing how `GlobalFilter` fits into the **Spring Cloud Gateway request lifecycle**?
Perfect 👍 Let’s visualize how a **Spring Cloud Gateway request flows** and where the `GlobalFilter` fits in.

Here’s a **Mermaid diagram**:

```mermaid
flowchart TD
    A[Client Request] --> B[Gateway Handler Mapping]
    B --> C[Route Matching]
    C --> D[Filter Chain Start]

    subgraph GlobalFilters
        D --> GF1[Pre Filter Logic - Logging Auth RateLimit]
        GF1 --> GF2[Route Specific Filters]
    end

    GF2 --> E[Netty HTTP Client -> Target Microservice]
    E --> F[Response from Microservice]

    subgraph GlobalFilters
        F --> PF1[Post Filter Logic - Modify Response Metrics]
    end

    PF1 --> G[Return Response to Client]

```

---

### 📌 Explanation

1. **Client Request** hits the API Gateway.
    
2. **HandlerMapping** finds the correct route.
    
3. The **GlobalFilter chain** executes:
    
    - **Pre-Filters** (before request is routed):
        
        - Logging
            
        - Security (JWT, OAuth, etc.)
            
        - Rate limiting
            
    - **Route-specific filters** (per-route logic).
        
4. Gateway forwards the request using **Reactor Netty HTTP Client** to the **target microservice**.
    
5. Response comes back.
    
6. **Global Post-Filters** run (e.g., response modification, metrics, headers).
    
7. Final **response returned to client**.
    

---

Would you like me to also **compare `GlobalFilter` vs `GatewayFilter` in a diagram**, so you can see clearly when to use each?
---
notion_page_id: 3f5db6aa-17a8-81fc-a821-c815b9b70362
---
Yes! **Spring Cloud Gateway is built on the Spring WebFlux reactive framework**, and that’s a key difference compared to traditional gateways like Zuul 1.x. Let me explain in detail:

---

## **1. Reactive Foundation**

- **Spring WebFlux** is a **reactive, non-blocking web framework** in Spring.
    
- It uses **Project Reactor** (`Mono` and `Flux`) for asynchronous, non-blocking programming.
    
- This means Spring Cloud Gateway can handle **thousands of concurrent requests with minimal threads**, unlike traditional servlet-based gateways that use one thread per request.
    

---

## **2. Benefits of Reactive Gateway**

|Feature|Benefit|
|---|---|
|Non-blocking|Gateway threads are not tied to I/O waits; higher throughput|
|Asynchronous|Can handle streaming responses or delayed services efficiently|
|Backpressure|Can control flow of requests from upstream to downstream|
|Scalability|Handles more concurrent requests with fewer resources|

---

## **3. How Routing Works Reactively**

When a request comes in:

1. **Gateway receives HTTP request**
    
2. Routes are defined reactively with **predicates** and **filters**
    
3. Request is sent to downstream service **non-blocking**
    
4. Response is returned asynchronously to the client
    

**Example Route with WebFlux:**

```java
@Bean
public RouteLocator customRouteLocator(RouteLocatorBuilder builder) {
    return builder.routes()
        .route("user-service", r -> r.path("/users/**")
            .filters(f -> f.addRequestHeader("X-Gateway", "SpringCloudGateway"))
            .uri("http://localhost:8081"))
        .build();
}
```

- Behind the scenes, the request and response are **Flux/Mono streams**.
    
- This allows **highly scalable reactive pipelines**, including pre/post filters.
    

---

## **4. Filters in Reactive Way**

- Filters can be **pre** (before routing) or **post** (after response)
    
- Example: Authentication filter
    

```java
@Component
public class AuthFilter implements GatewayFilter {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        // check token reactively
        return validateToken(exchange)
            .flatMap(valid -> valid ? chain.filter(exchange) : unauthorized(exchange));
    }
}
```

- `Mono<Void>` means **asynchronous, reactive completion**.
    
- No thread is blocked waiting for token validation.
    

---

## **5. Comparison to Traditional Zuul 1**

|Feature|Zuul 1|Spring Cloud Gateway|
|---|---|---|
|Thread Model|Servlet + blocking I/O|Reactive + non-blocking|
|Performance|Limited by threads|High concurrent throughput|
|Filters|Synchronous|Reactive|
|Built On|Servlet|WebFlux (Project Reactor)|

> Note: **Zuul 2** also moved to a non-blocking model, but Spring Cloud Gateway is the standard reactive choice in Spring ecosystem today.

---

✅ **Summary:**  
Spring Cloud Gateway leverages **Spring WebFlux** to provide a **reactive, non-blocking API gateway**, enabling high performance, scalability, and efficient resource utilization.

---

If you want, I can make a **diagram showing the reactive request flow in Spring Cloud Gateway** so you can visualize how a request travels through the gateway reactively.

Do you want me to do that?
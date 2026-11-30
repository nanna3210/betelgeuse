---
notion_page_id: 3f5db6aa-17a8-8186-8dd2-c2f5b75dc074
---
Great question — in the **Spring ecosystem**, load balancing can be done in two main ways: **client-side** and **server-side**. Let’s break them down clearly:

---

## ⚖️ Client-Side Load Balancing

- **Definition**: The client itself decides which server instance to call.
- **How it works in Spring**:
    - Traditionally handled by **Spring Cloud Netflix Ribbon** (now deprecated) or newer libraries like **Spring Cloud LoadBalancer**.
    - The client maintains a list of available service instances (usually fetched from a service registry like **Eureka**, **Consul**, or **Zookeeper**).
    - When making a request, the client picks one instance using a load-balancing strategy (round-robin, random, weighted, etc.).
- **Pros**:
    - No central load balancer needed.
    - Flexible strategies can be applied per client.
- **Cons**:
    - Each client must know about all service instances.
    - More complex client logic.
- **Example in Spring**:
    
    ```java
    @LoadBalanced
    @Bean
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }
    ```
    
    Here, the `RestTemplate` automatically distributes requests across service instances.

---

## 🖥️ Server-Side Load Balancing

- **Definition**: A central load balancer (like Nginx, HAProxy, AWS ELB, or Kubernetes Service) decides which server instance handles the request.
- **How it works in Spring**:
    - The client sends requests to a single endpoint (the load balancer).
    - The load balancer forwards the request to one of the backend service instances.
    - Spring applications don’t need to implement balancing logic — they just run behind the load balancer.
- **Pros**:
    - Simplifies client logic (clients only talk to one endpoint).
    - Easier to manage at scale.
- **Cons**:
    - Requires infrastructure setup (external load balancer).
    - Less flexible per-client customization.
- **Example in Spring**:
    - A Spring Boot app deployed behind **NGINX** or **Kubernetes Service**.
    - Clients call `http://my-service.company.com`, and the load balancer distributes traffic to multiple Spring instances.

---

## 🔍 Side-by-Side Comparison

|Aspect|Client-Side Load Balancing|Server-Side Load Balancing|
|---|---|---|
|Decision made by|Client library (Ribbon, Spring Cloud LB)|External load balancer (NGINX, ELB, K8s)|
|Service discovery|Client must know instances|Load balancer knows instances|
|Complexity|Higher on client|Higher on infrastructure|
|Flexibility|Per-client strategies|Centralized, uniform|
|Spring ecosystem example|`@LoadBalanced RestTemplate`|Deploy behind NGINX/Kubernetes Service|

---

👉 In practice, **Spring Cloud** often uses **client-side load balancing** when paired with a service registry (Eureka/Consul). But in containerized or cloud-native setups (like Kubernetes), **server-side load balancing** is more common, since the platform provides it out of the box.

Would you like me to sketch a **diagram showing request flow** for both approaches (client → service registry → instance vs client → load balancer → instance)? That might make the distinction even clearer.

Here's a clear breakdown of both approaches in the Spring ecosystem.

**Client-side load balancing** means the caller itself decides which instance to route to, using a list of available service addresses. **Server-side load balancing** delegates that decision to an external component — a proxy or gateway — sitting in front of the services.

Let's visualize both architectures side by side:---

### Client-side load balancing

The calling service is responsible for everything. It queries a **service registry** (typically Eureka or Consul) to get a list of healthy instances, then applies a load balancing algorithm locally to pick one and call it directly.

In Spring, you enable this by annotating a `RestTemplate` or `WebClient` bean with `@LoadBalanced`. Spring Cloud LoadBalancer (which replaced the older Ribbon) then intercepts outgoing requests and resolves the logical service name (e.g. `http://order-service/...`) into an actual host:port from the registry.

```java
@Bean
@LoadBalanced
public RestTemplate restTemplate() {
    return new RestTemplate();
}
```

The default strategy is round-robin, but you can swap in random selection or a custom `ReactorServiceInstanceLoadBalancer`.

---

### Server-side load balancing

Here the client knows nothing about individual instances — it just calls a single well-known address (the gateway or load balancer), and that component handles routing internally. **Spring Cloud Gateway** is the canonical Spring choice for this, though you can also sit behind an external ALB, NGINX, or HAProxy.

The gateway can route by path, header, host, or custom predicates, and it integrates with service discovery too (so it can still look up instance lists from Eureka internally):

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: order-service
          uri: lb://order-service
          predicates:
            - Path=/orders/**
```

The `lb://` prefix tells the gateway to use load-balanced resolution rather than a static URL.

---

### Which to use?

|Situation|Prefer|
|---|---|
|Service-to-service calls inside a microservices mesh|Client-side (`@LoadBalanced`)|
|Edge / ingress traffic from browsers or external APIs|Server-side (Spring Cloud Gateway)|
|Polyglot environment (non-JVM callers)|Server-side|
|You need routing rules, auth filters, rate limiting|Server-side|
|Lowest possible latency, no extra hops|Client-side|

In practice, many systems use **both** — Spring Cloud Gateway at the edge for inbound traffic, and `@LoadBalanced` WebClient for internal service-to-service calls.
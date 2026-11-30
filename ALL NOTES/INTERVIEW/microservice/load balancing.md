Here's a clear breakdown of both approaches in the Spring ecosystem.

**Client-side load balancing** means the caller itself decides which instance to route to, using a list of available service addresses. **Server-side load balancing** delegates that decision to an external component — a proxy or gateway — sitting in front of the services.

Let's visualize both architectures side by side:---


![spring_load_balancing_client_vs_server.svg](.assets/obsidian-1796022676920/Nanna-spring_load_balancing_client_vs_server.svg)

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
---
notion_page_id: 3f5db6aa-17a8-8191-8675-dfb3c46aba6e
---
Nice — I’ll give you a **complete, runnable, Java-bean-based** recipe for:

- configuring routes in **Spring Cloud Gateway** with a **CircuitBreaker** filter (via a `RouteLocator` bean),
    
- putting CircuitBreaker (Resilience4j) properties in `application.yml`,
    
- adding a fallback handler, and
    
- verifying everything via **Spring Boot Actuator** (routes, metrics, traces, CB state).
    

I'll keep the code ready-to-paste and then show the exact commands to **test** and **inspect via Actuator**.

---

## 1) Maven dependencies (gateway app)

Add these to your `pom.xml`. (Use Spring Boot 3.x / matching Spring Cloud release.)

```xml
<!-- core -->
<dependency>
  <groupId>org.springframework.cloud</groupId>
  <artifactId>spring-cloud-starter-gateway</artifactId>
</dependency>

<!-- resilience4j reactor integration for CircuitBreaker in gateway -->
<dependency>
  <groupId>org.springframework.cloud</groupId>
  <artifactId>spring-cloud-starter-circuitbreaker-reactor-resilience4j</artifactId>
</dependency>

<!-- actuator to inspect routes/metrics -->
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>

<!-- optional: Prometheus metrics scrape -->
<dependency>
  <groupId>io.micrometer</groupId>
  <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

> Make sure your Spring Cloud BOM and Spring Boot versions are compatible (Spring Boot 3.x → Spring Cloud 2023.x). I’m avoiding explicit version numbers here so you can match your project’s BOM.

---

## 2) Java bean-based `RouteLocator` with CircuitBreaker filter

Create a `GatewayConfig` class and a fallback controller. This uses the fluent `RouteLocatorBuilder` and attaches a `circuitBreaker` filter with a fallback URI.

```java
package com.example.gateway;

import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class GatewayConfig {

    @Bean
    public RouteLocator customRoutes(RouteLocatorBuilder builder) {
        return builder.routes()

            // Example: route to a payment service, with circuit breaker and fallback
            .route("payment-route", r ->
                r.path("/payment/**")
                 .filters(f -> f.circuitBreaker(c -> c
                     .setName("paymentCircuit")
                     .setFallbackUri("forward:/payment-fallback")))
                 .uri("http://localhost:9090") // downstream service
            )

            // another example route (booking)
            .route("booking-route", r ->
                r.path("/booking/**")
                 .uri("http://localhost:8087")
            )

            .build();
    }
}
```

Notes:

- `setName("paymentCircuit")` is the Resilience4j circuit-breaker instance name (used in `application.yml`).
    
- `setFallbackUri("forward:/payment-fallback")` forwards to a local endpoint in the gateway app — implement that endpoint to return the fallback.
    

---

## 3) Fallback controller (in the gateway app)

Add a reactive controller for the fallback:

```java
package com.example.gateway;

import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import reactor.core.publisher.Mono;

@RestController
public class FallbackController {

    @RequestMapping("/payment-fallback")
    public Mono<String> paymentFallback() {
        // return something appropriate (could be JSON). Keep reactive return type.
        return Mono.just("Payment service is unavailable. This is gateway fallback.");
    }
}
```

---

## 4) `application.yml` — management + Resilience4j properties

Put CB configuration and actuator exposure in `application.yml`:

```yaml
server:
  port: 8080

management:
  endpoints:
    web:
      exposure:
        include: "*"    # for dev/demo use; in prod list explicit endpoints
  endpoint:
    health:
      show-details: always

spring:
  # gateway routes are defined in Java, so nothing needed here for those; shown for clarity
  cloud:
    gateway:
      # (optional) global settings
      # globalfilters: []
      # default-filters: []

resilience4j:
  circuitbreaker:
    instances:
      paymentCircuit:
        registerHealthIndicator: true
        slidingWindowType: COUNT_BASED
        slidingWindowSize: 10
        minimumNumberOfCalls: 5
        failureRateThreshold: 50
        waitDurationInOpenState: 10s
        permittedNumberOfCallsInHalfOpenState: 2
```

Important points:

- The `instances.paymentCircuit` key matches the `setName("paymentCircuit")` from the `RouteLocator`.
    
- `registerHealthIndicator: true` causes Resilience4j to expose status via health/metrics (useful for actuator).
    

---

## 5) Optional: enable HTTP trace (to inspect requests)

If you want `/actuator/httptrace` (shows last N traces), add an `HttpTraceRepository` bean:

```java
import org.springframework.boot.actuate.trace.http.InMemoryHttpTraceRepository;
import org.springframework.context.annotation.Bean;
import org.springframework.stereotype.Component;

@Component
public class ActuatorConfig {
    @Bean
    public InMemoryHttpTraceRepository httpTraceRepository() {
        return new InMemoryHttpTraceRepository();
    }
}
```

And ensure `management.endpoints.web.exposure.include` contains `httptrace`.

---

## 6) Logging to watch Circuit Breaker events (helpful)

Add to `application.yml` (or logback config) for debug visibility:

```yaml
logging:
  level:
    io.github.resilience4j.circuitbreaker: DEBUG
    org.springframework.cloud.gateway: INFO
```

This helps you see when the circuit opens/half-opens in the gateway logs.

---

## 7) Run and test — manual test steps

Assume:

- Gateway runs on `localhost:8080`
    
- Downstream Payment service is `localhost:9090` and has endpoint `GET /payment/charge` (adjust to your paths).
    

**1. Start Payment service (or stop it to simulate failure).**  
**2. Start Gateway app.**

**3. Check gateway routes via Actuator**

```bash
# list gateway routes
curl -s http://localhost:8080/actuator/gateway/routes | jq .

# list available gateway actuator info
curl -s http://localhost:8080/actuator | jq .
```

If you don't have `jq`, just `curl http://localhost:8080/actuator/gateway/routes` and read JSON.

**4. Send requests through the gateway**  
Send a request via the gateway to the payment endpoint:

```bash
curl -i http://localhost:8080/payment/charge
```

- If the downstream is healthy: you will get the real response.
    
- If the downstream fails (or you shut it down): requests count as failures. After reaching the configured threshold (`failureRateThreshold` and `minimumNumberOfCalls`), Resilience4j opens the circuit and the gateway returns the **fallback** immediately (the content from `/payment-fallback`).
    

**5. Trigger enough failing requests to open the circuit**  
Example loop (Linux/macOS / WSL):

```bash
for i in {1..12}; do curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/payment/charge; sleep .2; done
```

**6. Inspect metrics & circuit state via Actuator**

- List metrics:
    

```bash
curl -s http://localhost:8080/actuator/metrics | jq '.names[]' | grep circuitbreaker || true
```

- Query a particular metric (example; metric names can vary slightly depending on micrometer version):
    

```bash
curl -s http://localhost:8080/actuator/metrics/resilience4j.circuitbreaker.state | jq .
```

If that exact metric name doesn't exist, inspect the full `/actuator/metrics` list and search for `resilience4j` or `circuitbreaker`.

**7. Check health (Resilience4j health indicator)**

```bash
curl -s http://localhost:8080/actuator/health | jq .
```

When `registerHealthIndicator: true`, resilience health may be included.

**8. See HTTP traces (last requests)**

```bash
curl -s http://localhost:8080/actuator/httptrace | jq .
```

(Requires `InMemoryHttpTraceRepository` bean from step 5)

---

## 8) How Gateway uses Resilience4j internally (quick summary)

- The `CircuitBreaker` filter creates/looks up a Resilience4j CircuitBreaker instance by the **name** you set (e.g., `paymentCircuit`).
    
- Resilience4j tracks failures/successes and flips state (CLOSED → OPEN → HALF_OPEN) according to your `application.yml` settings.
    
- The Gateway’s `fallbackUri` is invoked when the circuit is open (or the operation fails and fallback is defined).
    

---

## 9) Handy troubleshooting tips

- If your `actuator/gateway/routes` is empty, verify your `RouteLocator` bean is actually picked up (component scan & package).
    
- If circuit never opens: ensure your downstream returns HTTP 5xx (gateway treats 5xx as failures) OR check what Resilience4j counts as a failure (exceptions/HTTP statuses depending on configuration).
    
- If metrics aren't appearing, ensure Micrometer/Prometheus dependency is present and that `management.endpoints.web.exposure.include` includes `metrics`.
    
- If actuator endpoints are protected by Spring Security, authenticate (or temporarily disable security for dev).
    

---

## 10) Example full project layout (quick)

```
gateway/
 ├─ src/main/java/com/example/gateway/GatewayConfig.java       (RouteLocator bean)
 ├─ src/main/java/com/example/gateway/FallbackController.java  (fallback handler)
 ├─ src/main/resources/application.yml
 └─ pom.xml (includes gateway, resilience4j reactor, actuator, micrometer-prometheus)
```

---

## TL;DR / Quick paste (most important pieces)

### RouteLocator (bean)

```java
@Bean
public RouteLocator routes(RouteLocatorBuilder b) {
  return b.routes()
    .route("payment", r -> r.path("/payment/**")
        .filters(f -> f.circuitBreaker(c -> c.setName("paymentCircuit")
                                             .setFallbackUri("forward:/payment-fallback")))
        .uri("http://localhost:9090"))
    .build();
}
```

### application.yml (most important bits)

```yaml
management:
  endpoints:
    web:
      exposure:
        include: "*"

resilience4j:
  circuitbreaker:
    instances:
      paymentCircuit:
        slidingWindowSize: 10
        minimumNumberOfCalls: 5
        failureRateThreshold: 50
        waitDurationInOpenState: 10s
```

### Test

- `curl http://localhost:8080/payment/charge` — route via gateway
    
- `curl http://localhost:8080/actuator/gateway/routes` — list routes
    
- `curl http://localhost:8080/actuator/metrics | jq` — search `resilience4j` metrics
    

---

If you want, I can:

- generate a **minimal GitHub-ready sample project** (pom + gateway app + small mock payment service) you can run locally, OR
    
- extend the `RouteLocator` example to demonstrate **multiple circuit breaker instances** and **per-route custom configs** loaded from `application.yml` (so you can centralize CB names in YAML).
    

Which one would you like next?
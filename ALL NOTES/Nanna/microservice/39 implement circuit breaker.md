---
notion_page_id: 3f5db6aa-17a8-8199-b700-cb84defa2003
---
Great follow-up 👌 Let’s walk through **how to implement both approaches** (service-level vs gateway-level circuit breakers) in Spring Boot with Spring Cloud.

---

# 🟢 **1. Circuit Breaker at Service Level (Per Microservice)**

Here, each service (e.g., **Booking-Service**) uses **Resilience4j** when calling downstream services (e.g., Payment-Service).

### ✅ Dependencies (in Booking-Service `pom.xml`):

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
```

---

### ✅ Service Code (Booking → Payment)

```java
@Service
public class BookingService {

    private final WebClient.Builder webClientBuilder;

    public BookingService(WebClient.Builder webClientBuilder) {
        this.webClientBuilder = webClientBuilder;
    }

    @CircuitBreaker(name = "paymentService", fallbackMethod = "paymentFallback")
    public String makePayment() {
        return webClientBuilder.build()
                .get()
                .uri("http://payment-service/pay")
                .retrieve()
                .bodyToMono(String.class)
                .block();  // or return Mono<String> if reactive
    }

    public String paymentFallback(Throwable t) {
        return "Payment service unavailable. Booking created as pending.";
    }
}
```

---

### ✅ Configuration (`application.yml`)

```yaml
resilience4j:
  circuitbreaker:
    instances:
      paymentService:
        sliding-window-size: 5
        minimum-number-of-calls: 3
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
        permitted-number-of-calls-in-half-open-state: 2
```

**Flow:** Booking-Service applies its own circuit breaker logic for Payment-Service calls.

---

# 🔵 **2. Circuit Breaker at Gateway Level**

Here, **Spring Cloud Gateway** applies circuit breakers before forwarding requests to downstream services.

### ✅ Dependencies (`pom.xml` in API Gateway)

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-gateway</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-reactor-resilience4j</artifactId>
</dependency>
```

---

### ✅ Gateway Routes (`application.yml`)

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: payment-service
          uri: http://localhost:9090
          predicates:
            - Path=/payment/**
          filters:
            - name: CircuitBreaker
              args:
                name: paymentServiceCircuit
                fallbackUri: forward:/payment-fallback

        - id: booking-service
          uri: http://localhost:8087
          predicates:
            - Path=/booking/**
```

---

### ✅ Gateway Fallback Controller

```java
@RestController
public class GatewayFallbackController {

    @RequestMapping("/payment-fallback")
    public String paymentFallback() {
        return "Payment Service is currently unavailable (fallback from Gateway).";
    }
}
```

---

# ⚖️ **Comparison in Implementation**

|Feature|Service-Level Circuit Breaker|Gateway-Level Circuit Breaker|
|---|---|---|
|**Scope**|Only protects one service’s downstream calls|Protects all incoming requests at entry point|
|**Granularity**|Fine-grained (custom per service)|Coarse-grained (same logic for all)|
|**Setup**|Add Resilience4j inside each service|Configure in Gateway only|
|**Fallback**|Service decides what to return|Gateway returns a generic/system-wide fallback|

---

👉 Nanna, do you want me to give you a **ready-to-run demo project setup** (Booking-Service + Payment-Service + Gateway) so you can test both approaches in action?
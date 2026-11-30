---
notion_page_id: 3f5db6aa-17a8-81c4-b61f-c869d32f6fff
---
Perfect question 👍 — let’s implement a **fallback mechanism** in **Spring Cloud Gateway with Resilience4j** using a **separate controller**.

---

# 🔹 Step 1: Add dependencies

In `pom.xml` of your **API Gateway**:

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-gateway</artifactId>
</dependency>

<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
</dependency>

<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

---

# 🔹 Step 2: Configure Circuit Breaker in `application.yml`

Example for a `payment-service` route:

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: payment-service
          uri: http://localhost:9090
          predicates:
            - Path=/payments/**
          filters:
            - name: CircuitBreaker
              args:
                name: paymentCircuitBreaker
                fallbackUri: forward:/fallback/payment
```

🔎 Here:

- `CircuitBreaker` filter wraps the call to `payment-service`.
    
- If it fails, it forwards to `/fallback/payment`.
    

---

# 🔹 Step 3: Create a Separate Fallback Controller

Define a fallback controller in your API Gateway app:

```java
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class FallbackController {

    @GetMapping("/fallback/payment")
    public ResponseEntity<String> paymentServiceFallback() {
        return ResponseEntity
                .status(503)
                .body("Payment Service is currently unavailable. Please try again later.");
    }

    @GetMapping("/fallback/booking")
    public ResponseEntity<String> bookingServiceFallback() {
        return ResponseEntity
                .status(503)
                .body("Booking Service is currently unavailable. Please try again later.");
    }
}
```

👉 You can add multiple fallbacks for different services.

---

# 🔹 Step 4: Configure Resilience4j Circuit Breaker Properties

```yaml
resilience4j:
  circuitbreaker:
    instances:
      paymentCircuitBreaker:
        registerHealthIndicator: true
        slidingWindowSize: 5
        minimumNumberOfCalls: 3
        failureRateThreshold: 50
        waitDurationInOpenState: 10s
```

---

# 🔹 Step 5: Check via Actuator

Enable actuator endpoints in `application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,circuitbreakerevents,metrics
```

Now check:

```
http://localhost:8080/actuator/circuitbreakerevents
http://localhost:8080/actuator/health
```

---

✅ **Flow:**

1. Client calls `http://gateway/payments/...`
    
2. Gateway applies Circuit Breaker
    
3. If `payment-service` is DOWN or slow → request is forwarded to `/fallback/payment`
    
4. `FallbackController` responds with a safe fallback message
    

---

👉 Nanna, do you want me to also show you the **Java DSL (RouteLocator bean)** approach instead of `application.yml`, so you can configure the fallback logic programmatically in your Gateway?
---
notion_page_id: 3f5db6aa-17a8-8159-89f7-e6d3b139af48
---
Great question 👍. In real-world microservices, we always add a **fallback mechanism** to Feign clients so that if the downstream service (like your `payment-service`) is **down / slow / failing**, your `booking-service` doesn’t crash but instead returns a **default response**.

---

# ✅ Step 1: Feign Client with Fallback

```java
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;

@FeignClient(
    name = "payment-service", 
    fallback = PaymentServiceClientFallback.class
)
public interface PaymentServiceClient {

    @GetMapping("/payment/hello")
    String sayHelloFromPayment();
}
```

- `name = "payment-service"` → matches the `spring.application.name` in payment-service.
    
- `fallback = PaymentServiceClientFallback.class` → tells Feign to use this fallback if the call fails.
    

---

# ✅ Step 2: Fallback Class

```java
import org.springframework.stereotype.Component;

@Component
public class PaymentServiceClientFallback implements PaymentServiceClient {

    @Override
    public String sayHelloFromPayment() {
        return "Payment Service is unavailable. Please try again later.";
    }
}
```

This will be used whenever `payment-service` is **down** or Feign **fails to connect**.

---

# ✅ Step 3: Enable Feign & Circuit Breaker in `BookingServiceApplication`

```java
@SpringBootApplication
@EnableFeignClients
@EnableCircuitBreaker   // if using Resilience4j or Hystrix
public class BookingServiceApplication {
    public static void main(String[] args) {
        SpringApplication.run(BookingServiceApplication.class, args);
    }
}
```

---

# ✅ Step 4: Controller Using Feign

```java
@RestController
@RequestMapping("/booking")
public class BookingController {

    private final PaymentServiceClient paymentServiceClient;

    public BookingController(PaymentServiceClient paymentServiceClient) {
        this.paymentServiceClient = paymentServiceClient;
    }

    @GetMapping("/hello")
    public String sayHello() {
        return "Hello from Booking Service!";
    }

    @GetMapping("/payment-hello")
    public String callPaymentService() {
        return paymentServiceClient.sayHelloFromPayment();
    }
}
```

---

# ✅ Step 5: Dependency Setup

In `pom.xml` of `booking-service`:

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-openfeign</artifactId>
</dependency>

<!-- For circuit breaker (Resilience4j) -->
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>
```

---

# ✅ Step 6: Configuration (`application.yml` in booking-service)

```yaml
server:
  port: 8087

spring:
  application:
    name: booking-service
  cloud:
    openfeign:
      circuitbreaker:
        enabled: true  # enable circuit breaker support

eureka:
  client:
    service-url:
      defaultZone: http://localhost:8761/eureka/
```

---

# 🔄 Test Flow

1. Start **Eureka Server**.
    
2. Start **booking-service** and **payment-service**.
    
    - Call → `http://localhost:8087/booking/payment-hello` → returns: `"Hello from Payment Service!"`.
        
3. Stop **payment-service**.
    
    - Call → `http://localhost:8087/booking/payment-hello` → now fallback triggers:  
        `"Payment Service is unavailable. Please try again later."`.
        

---

👉 That’s how `@FeignClient` + **Fallback** works.

Would you like me to also show you the **Resilience4j configuration** (so you can control retries, timeouts, and circuit breaker states) along with actuator endpoints to monitor the circuit breaker?
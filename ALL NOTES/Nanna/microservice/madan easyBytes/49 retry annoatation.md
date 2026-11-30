---
notion_page_id: 3f5db6aa-17a8-8127-a8c8-deab99549536
---
Got it 👍 You want to see how `@Retry` (from **Resilience4j**) works with a **fallback method** in Spring Boot. Let’s break it step by step:

---

## 1️⃣ Add Dependencies

Make sure your service (e.g., `booking-service`) has:

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-circuitbreaker-resilience4j</artifactId>
</dependency>

<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-aop</artifactId>
</dependency>
```

⚡ AOP is required because `@Retry`, `@CircuitBreaker`, etc. are proxies.

---

## 2️⃣ Enable Resilience4j in `application.yml`

```yaml
resilience4j:
  retry:
    instances:
      paymentServiceRetry:       # retry name
        max-attempts: 3          # 1 original + 2 retries
        wait-duration: 2s        # wait 2s between retries
        retry-exceptions:
          - java.io.IOException
          - org.springframework.web.client.HttpServerErrorException
        ignore-exceptions:
          - java.lang.IllegalArgumentException
```

---

## 3️⃣ Service Layer with `@Retry` + Fallback

```java
import io.github.resilience4j.retry.annotation.Retry;
import org.springframework.stereotype.Service;

@Service
public class PaymentCallerService {

    private final PaymentServiceClient paymentClient;

    public PaymentCallerService(PaymentServiceClient paymentClient) {
        this.paymentClient = paymentClient;
    }

    @Retry(name = "paymentServiceRetry", fallbackMethod = "paymentFallback")
    public String callPaymentHello() {
        // Calls Feign client
        return paymentClient.sayHelloFromPayment();
    }

    // ⚡ Fallback method must have SAME signature + Throwable at end
    public String paymentFallback(Throwable throwable) {
        return "⚠️ Payment Service is down. Fallback response triggered!";
    }
}
```

---

## 4️⃣ Controller to Trigger It

```java
@RestController
@RequestMapping("/booking")
public class BookingController {

    private final PaymentCallerService paymentCaller;

    public BookingController(PaymentCallerService paymentCaller) {
        this.paymentCaller = paymentCaller;
    }

    @GetMapping("/payment-hello")
    public String callPayment() {
        return paymentCaller.callPaymentHello();
    }
}
```

---

## 🔄 Flow

1. `GET /booking/payment-hello` → Booking service calls Payment service.
    
2. If Payment fails:
    
    - Retry 2 more times (with `2s` wait each).
        
    - If still failing → call `paymentFallback(Throwable ex)`.
        
3. Response → `"⚠️ Payment Service is down. Fallback response triggered!"`.
    

---

## ⚡ Key Notes

- `@Retry` can be applied on any method (service or controller).
    
- Fallback method **must** match signature, with an extra `Throwable` argument.
    
- Combine with `@CircuitBreaker` for better resilience:
    

```java
@CircuitBreaker(name = "paymentServiceCB", fallbackMethod = "paymentFallback")
@Retry(name = "paymentServiceRetry", fallbackMethod = "paymentFallback")
```

---

👉 Do you want me to extend this and show a **combined example with both `@Retry` and `@CircuitBreaker` together** (with different fallback strategies)?
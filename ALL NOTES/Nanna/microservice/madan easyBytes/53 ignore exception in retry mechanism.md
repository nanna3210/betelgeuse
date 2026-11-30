---
notion_page_id: 3f5db6aa-17a8-8178-832b-dcce38cdc749
---
Good question 👍 In Spring Retry (which integrates with Spring Boot and Resilience4j), you can configure **which exceptions to retry on** and which to **ignore (not retry)**.

---

## 🔹 Using `@Retryable` and `@Recover`

### Example: Ignoring Specific Exceptions

```java
@Service
public class PaymentService {

    // Retry 3 times for RuntimeException, but ignore IllegalArgumentException
    @Retryable(
        value = { RuntimeException.class },
        exclude = { IllegalArgumentException.class },  // Ignored, no retry
        maxAttempts = 3,
        backoff = @Backoff(delay = 2000, multiplier = 2) // exponential backoff
    )
    public String processPayment(String paymentId) {
        if (paymentId.equals("bad")) {
            throw new IllegalArgumentException("Invalid payment ID"); // will not retry
        }
        if (paymentId.equals("fail")) {
            throw new RuntimeException("Temporary issue"); // will retry
        }
        return "Payment processed for " + paymentId;
    }

    @Recover
    public String recover(RuntimeException e, String paymentId) {
        return "Fallback: Payment failed for " + paymentId + " after retries. Reason: " + e.getMessage();
    }
}
```

✅ Here:

- `RuntimeException` will trigger retry (max 3 attempts, exponential backoff).
    
- `IllegalArgumentException` will **not retry** → it fails immediately.
    
- `@Recover` is the fallback method executed when retries are exhausted.
    

---

## 🔹 Configuration via `application.yml`

You can also configure retry rules via `application.yml` when using **Spring Retry with Resilience4j**:

```yaml
resilience4j.retry:
  instances:
    paymentServiceRetry:
      max-attempts: 3
      wait-duration: 2s
      retry-exceptions:
        - java.io.IOException
        - org.springframework.web.client.ResourceAccessException
      ignore-exceptions:
        - java.lang.IllegalArgumentException
```

✅ Meaning:

- Retries happen for `IOException` and `ResourceAccessException`.
    
- `IllegalArgumentException` is ignored → no retry.
    

---

## 🔹 Retry + Circuit Breaker Integration

You can **wrap retry inside a circuit breaker** for better resilience:

```java
@CircuitBreaker(name = "paymentServiceCB", fallbackMethod = "paymentFallback")
@Retry(name = "paymentServiceRetry")  // retried before fallback
public String callPaymentService(String paymentId) {
    // simulate external call
    if (new Random().nextBoolean()) {
        throw new RuntimeException("Payment service not responding");
    }
    return "Success for " + paymentId;
}

public String paymentFallback(String paymentId, Throwable t) {
    return "Payment service is unavailable. Please try later.";
}
```

Here:

- Retry logic will try a few times.
    
- If still failing → circuit breaker fallback kicks in.
    

---

👉 Do you want me to show this **retry+ignore+backoff** pattern **inside `RouteLocatorBuilder`** (Gateway filters), or keep it as **@Retryable/@Recover** inside service classes?
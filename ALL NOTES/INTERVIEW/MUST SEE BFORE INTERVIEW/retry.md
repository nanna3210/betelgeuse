---
notion_page_id: 3f5db6aa-17a8-81fe-b535-eb965e8ea2c3
---
That annotation is part of **Resilience4j’s Retry module** in Spring Boot. It tells Spring to wrap the method with retry logic, so if the call fails, it will automatically retry according to the configuration you defined in `application.yml`.

---

## 🔑 Meaning of `@Retry(name = "paymentRetry")`

- **Annotation**: Marks a method to be retried when exceptions occur.
- **`name = "paymentRetry"`**: Refers to the retry configuration block in your YAML (e.g., `resilience4j.retry.instances.paymentRetry`).
- When the method throws a retryable exception, Resilience4j will retry it based on the configured attempts and wait duration.

---

## ⚙️ Example Usage

```java
@Service
public class PaymentService {

    @Retry(name = "paymentRetry")
    public String processPayment(PaymentRequest request) {
        // Call external payment API
        if (Math.random() > 0.7) {
            throw new RuntimeException("Payment API failed");
        }
        return "Payment successful";
    }
}
```

### YAML Config

```yaml
resilience4j:
  retry:
    instances:
      paymentRetry:
        max-attempts: 3
        wait-duration: 500ms
```

- **max-attempts: 3** → Try up to 3 times.
- **wait-duration: 500ms** → Wait 500ms between retries.

---

## 📊 Enterprise Patterns

- Combine **`@Retry`** with **CircuitBreaker** to avoid hammering a failing service.
- Use **Fallback methods** with `@Retry` to gracefully handle persistent failures.
- Often paired with **TimeLimiter** to ensure retries don’t hang indefinitely.

---

## ✅ Summary

`@Retry(name = "paymentRetry")` means:

- Wrap the method with retry logic.
- Use the `paymentRetry` configuration from YAML.
- Automatically retry failed calls up to the configured attempts.

---

Would you like me to also show you a **Mermaid sequence diagram of a retry flow** (Method call → Failure → Retry attempt 1 → Retry attempt 2 → Success/Failure → Return) so you can visualize how Resilience4j retries work step by step?

When we say **“Retry only transient failures”** in the context of **Resilience4j Retry** (or any retry mechanism), it means:

---

## 🔑 What Transient Failures Are

- **Temporary issues** that are likely to succeed if retried.
- Examples:
    - **Network glitches** (packet loss, temporary disconnect).
    - **Timeouts** due to momentary slowness.
    - **Rate limit exceeded** (service says “try again later”).
    - **Database deadlocks** that resolve on retry.

---

## 🚫 What NOT to Retry

- **Permanent failures** → retrying won’t help.
    - Invalid input (e.g., wrong credit card number).
    - Authentication errors (wrong password, expired token).
    - Business logic violations (e.g., “account balance too low”).
    - Non‑recoverable exceptions (e.g., `NullPointerException`).

Retrying these wastes resources and can even make things worse.

---

## ⚙️ How Enterprises Handle This

- Configure **retry exception lists**:
    
    ```yaml
    resilience4j:
      retry:
        instances:
          paymentRetry:
            max-attempts: 3
            wait-duration: 500ms
            retry-exceptions:
              - java.io.IOException
              - java.net.SocketTimeoutException
            ignore-exceptions:
              - com.example.InvalidPaymentException
    ```
    
- **`retry-exceptions`** → only retry transient errors.
- **`ignore-exceptions`** → skip retry for permanent failures.

---

## ✅ Summary

- **Retry only transient failures** means:
    - Don’t blindly retry everything.
    - Only retry errors that are temporary and likely to succeed on another attempt.
    - Configure exception lists to separate transient vs permanent failures.

---

Would you like me to also sketch a **Mermaid sequence diagram** showing a retry flow where transient failures are retried but permanent failures immediately return an error? That would make the distinction crystal clear visually.
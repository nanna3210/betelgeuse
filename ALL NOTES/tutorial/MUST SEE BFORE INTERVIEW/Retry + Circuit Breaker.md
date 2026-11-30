---
notion_page_id: 3f5db6aa-17a8-81be-99e1-c3b1f594a574
---
# 🚀 Retry + Circuit Breaker Together in Spring Boot

This is one of the MOST common real production resilience patterns.

Companies combine:

- 👉 Resilience4j Retry
    
- Circuit Breaker
    

because they solve DIFFERENT problems.

---

# 🧠 Why Use Both?

## Retry handles:

Temporary/transient failures

Example:

- network glitch
    
- temporary timeout
    
- short DB spike
    

---

## Circuit Breaker handles:

Repeated/system-wide failures

Example:

- service completely down
    
- dependency outage
    
- cascading failures
    

---

# 🎭 Real Production Example

```text
Order Service
    ↓
Payment Service
```

Suppose:

- payment timeout once → retry may fix it ✅
    
- payment service down for 5 mins → retries useless ❌
    

That’s where:

- Retry first
    
- Circuit breaker later
    

---

# 🔥 Combined Flow

```text
Request
   ↓
Retry attempts
   ↓
Still failing?
   ↓
Circuit breaker counts failures
   ↓
Threshold crossed?
   ↓
Circuit opens
   ↓
Fallback method executes
```

---

# 🚀 Real Sequence Example

```text
Attempt 1 → timeout
Attempt 2 → timeout
Attempt 3 → timeout
 ↓
Circuit breaker records failure
 ↓
Many failures accumulate
 ↓
Circuit opens
 ↓
Future calls blocked immediately
```

---

# ⚙️ STEP-BY-STEP IMPLEMENTATION

---

# 1️⃣ Dependency

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
</dependency>
```

---

# 2️⃣ Service Implementation

```java
@Service
public class OrderService {

    @Autowired
    private PaymentClient paymentClient;

    @Autowired
    private OrderRepository orderRepository;

    @Retry(name = "paymentRetry")
    @CircuitBreaker(
        name = "paymentCircuitBreaker",
        fallbackMethod = "paymentFallback"
    )
    public OrderResponse placeOrder(OrderRequest request) {

        paymentClient.makePayment(
                new PaymentRequest(request.getAmount())
        );

        Order order = new Order();
        order.setOrderStatus("CONFIRMED");

        orderRepository.save(order);

        return new OrderResponse(
                "CONFIRMED",
                "Order placed successfully"
        );
    }

    public OrderResponse paymentFallback(
            OrderRequest request,
            Exception ex
    ) {

        Order order = new Order();

        order.setOrderStatus("PENDING");

        order.setFailureReason(ex.getMessage());

        orderRepository.save(order);

        return new OrderResponse(
                "PENDING",
                "Order received and will be processed shortly."
        );
    }
}
```

---

# 🔥 IMPORTANT EXECUTION ORDER

This is critical.

Execution happens like:

```text
Retry
   ↓
Circuit Breaker
   ↓
Fallback
```

---

# 🧠 Meaning

## First:

Retry attempts happen.

Example:

```text
3 retries
```

---

## Then:

If all retries fail:

- circuit breaker records failure
    

---

## Then:

Fallback executes.

---

# ⚙️ Retry Configuration

```yaml
resilience4j:
  retry:
    instances:
      paymentRetry:
        max-attempts: 3
        wait-duration: 2s
```

---

# ⚙️ Circuit Breaker Configuration

```yaml
resilience4j:
  circuitbreaker:
    instances:
      paymentCircuitBreaker:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
```

---

# 🧠 What Circuit Breaker States Mean

---

# CLOSED ✅

```text
Everything normal
Requests allowed
```

---

# OPEN ❌

```text
Too many failures
Requests blocked immediately
Fallback triggered
```

---

# HALF_OPEN ⚠️

```text
Testing if service recovered
Few trial requests allowed
```

---

# 🎭 Full Flow Diagram

```text
Client
  ↓
Order Service
  ↓
Retry Attempt 1
  ↓
Retry Attempt 2
  ↓
Retry Attempt 3
  ↓
Still Failed?
  ↓
Circuit Breaker records failure
  ↓
Threshold exceeded?
  ↓
Circuit OPEN
  ↓
Fallback Method
  ↓
Save Order PENDING
  ↓
Return Friendly Response
```

---

# 🔥 HUGE PRODUCTION BENEFIT

Without circuit breaker:

```text
1000 requests
 ↓
all hit dead service
 ↓
thread pool exhausted
 ↓
system collapse
```

---

With circuit breaker:

```text
Failures detected
 ↓
circuit opens
 ↓
future calls fail fast
 ↓
system survives
```

---

# 🧠 Real Amazon/Uber Style Pattern

Usually:

```text
Retry few times
 ↓
Fallback
 ↓
Save PENDING
 ↓
Kafka event
 ↓
Background retry
 ↓
Eventually confirm order
```

---

# ⚠️ IMPORTANT BEST PRACTICE

## Retry ONLY transient failures

Good:

- timeout
    
- temporary network issue
    

Bad:

- validation error
    
- bad request
    
- authentication failure
    

---

# ⚙️ Retry Specific Exceptions

```yaml
retry-exceptions:
  - java.net.SocketTimeoutException
```

---

# 🔥 VERY IMPORTANT PRODUCTION TIP

Never aggressively retry:

- payment systems
    
- external APIs
    

Otherwise:

```text
retry storm
```

can kill downstream systems.

---

# 🎯 Interview-Ready Answer

> Retry and Circuit Breaker are commonly used together in resilient microservices. Retry handles transient failures by attempting the operation multiple times, while Circuit Breaker prevents repeated calls to failing services once a failure threshold is crossed. In Spring Boot with Resilience4j, retries are attempted first, and if all retries fail, the Circuit Breaker records the failure and eventually opens the circuit, triggering fallback methods for graceful degradation.

---

# 🚀 Best Next Topics

You are now ready for:

- Retry + CircuitBreaker + TimeLimiter
    
- Bulkhead pattern
    
- RateLimiter pattern
    
- Kafka retry + DLT
    
- Saga pattern
    
- Idempotency in payment retries
    
- Real distributed failure handling
    

Just tell me 👍
Perfect, Nav — let’s code out both scenarios so you can see the difference in **order of Retry, CircuitBreaker, and Fallback**.

---

## 🔑 Scenario 1: **Retry → CircuitBreaker → Fallback**

Here, we retry first, then let the circuit breaker decide, and finally fall back if all fails.

```java
@Service
public class PaymentService {

    @Retry(name = "paymentRetry")
    @CircuitBreaker(name = "paymentCircuitBreaker", fallbackMethod = "paymentFallback")
    public String processPayment(PaymentRequest request) {
        // Simulate external call
        if (Math.random() > 0.7) {
            throw new RuntimeException("Payment API failed");
        }
        return "Payment successful";
    }

    // Fallback method
    public String paymentFallback(PaymentRequest request, Throwable t) {
        return "Payment service unavailable, please try later.";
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
  circuitbreaker:
    instances:
      paymentCircuitBreaker:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
```

---

## 🔑 Scenario 2: **CircuitBreaker → Retry → Fallback**

Here, the circuit breaker guards first. If closed, retries happen. If open, fallback is triggered immediately.

```java
@Service
public class PaymentService {

    @CircuitBreaker(name = "paymentCircuitBreaker", fallbackMethod = "paymentFallback")
    @Retry(name = "paymentRetry")
    public String processPayment(PaymentRequest request) {
        // Simulate external call
        if (Math.random() > 0.7) {
            throw new RuntimeException("Payment API failed");
        }
        return "Payment successful";
    }

    // Fallback method
    public String paymentFallback(PaymentRequest request, Throwable t) {
        return "Payment service unavailable, please try later.";
    }
}
```

### YAML Config (same as above)

```yaml
resilience4j:
  retry:
    instances:
      paymentRetry:
        max-attempts: 3
        wait-duration: 500ms
  circuitbreaker:
    instances:
      paymentCircuitBreaker:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s
```

---

## 📊 Key Difference

- **Scenario 1 (Retry → CircuitBreaker)**:
    - Retries happen even if the service is unstable, then breaker trips.
- **Scenario 2 (CircuitBreaker → Retry)**:
    - Breaker checks health first; if open, retries are skipped → fallback immediately.
    - Safer in enterprise apps to avoid retry storms.

---

Would you like me to also show you a **Mermaid sequence diagram comparing both flows side‑by‑side** so you can visually see how the request travels differently depending on the annotation order?
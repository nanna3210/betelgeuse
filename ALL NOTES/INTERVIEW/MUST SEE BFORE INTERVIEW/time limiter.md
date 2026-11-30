---
notion_page_id: 3f5db6aa-17a8-8161-bdb2-e44ead6d745a
---
# 🚀 Retry + CircuitBreaker + TimeLimiter Together

This is a very strong **production-grade resilience setup** used in microservices.

Using only Retry or Circuit Breaker is often not enough.

Modern systems combine:

- 👉 Resilience4j Retry
    
- Circuit Breaker
    
- TimeLimiter
    

to handle:

- slow services
    
- temporary failures
    
- dead services
    
- cascading failures
    

---

# 🧠 What Each One Solves

|Pattern|Problem Solved|
|---|---|
|Retry|Temporary/transient failures|
|Circuit Breaker|Repeated failures|
|TimeLimiter|Slow/hanging services|

---

# 🎭 Real Production Problem

Suppose:

```text
Order Service
    ↓
Payment Service
```

Issues:

- payment sometimes slow
    
- sometimes timeout
    
- sometimes completely down
    

Without resilience:

```text
threads get blocked
 ↓
thread pool exhaustion
 ↓
system crash
```

---

# 🚀 Combined Protection Flow

```text
Request
   ↓
TimeLimiter starts timer
   ↓
Retry attempts
   ↓
Still failing?
   ↓
CircuitBreaker records failures
   ↓
Threshold crossed?
   ↓
Circuit OPEN
   ↓
Fallback method
```

---

# 🔥 WHAT TIMELIMITER DOES

Suppose downstream service hangs forever:

```text
Payment service never responds
```

Without timeout:

```text
thread blocked forever
```

Very dangerous.

---

# ✅ TimeLimiter

Cuts request after timeout:

```text
Timeout after 2 seconds
```

---

# 🎭 FULL FLOW DIAGRAM

```text
Client
  ↓
Order Service
  ↓
TimeLimiter (2 sec max)
  ↓
Retry Attempt 1
  ↓
Retry Attempt 2
  ↓
Retry Attempt 3
  ↓
Still failing?
  ↓
CircuitBreaker records failure
  ↓
Too many failures?
  ↓
Circuit OPEN
  ↓
Fallback
  ↓
Save Order PENDING
  ↓
Friendly Response
```

---

# 🚀 STEP-BY-STEP IMPLEMENTATION

---

# 1️⃣ Dependency

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
</dependency>
```

---

# 2️⃣ Async Requirement (IMPORTANT)

👉 TimeLimiter works with:

- `CompletableFuture`
    
- async calls
    

---

# ⚙️ Service Implementation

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
            fallbackMethod = "fallback"
    )
    @TimeLimiter(name = "paymentTimeLimiter")
    public CompletableFuture<OrderResponse> placeOrder(
            OrderRequest request
    ) {

        return CompletableFuture.supplyAsync(() -> {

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
        });
    }

    public CompletableFuture<OrderResponse> fallback(
            OrderRequest request,
            Exception ex
    ) {

        Order order = new Order();

        order.setOrderStatus("PENDING");

        order.setFailureReason(ex.getMessage());

        orderRepository.save(order);

        return CompletableFuture.completedFuture(
                new OrderResponse(
                        "PENDING",
                        "Order received and will be processed shortly."
                )
        );
    }
}
```

---

# ⚙️ Configuration

```yaml
resilience4j:

  retry:
    instances:
      paymentRetry:
        max-attempts: 3
        wait-duration: 2s

  circuitbreaker:
    instances:
      paymentCircuitBreaker:
        sliding-window-size: 10
        failure-rate-threshold: 50
        wait-duration-in-open-state: 10s

  timelimiter:
    instances:
      paymentTimeLimiter:
        timeout-duration: 2s
```

---

# 🧠 EXECUTION ORDER

Very important:

```text
TimeLimiter
    ↓
Retry
    ↓
CircuitBreaker
    ↓
Fallback
```

---

# 🔥 WHAT HAPPENS IN REALITY

---

# CASE 1 → Temporary Slow Response

```text
Attempt 1 timeout
Attempt 2 success
```

Retry fixes issue.

---

# CASE 2 → Service Down

```text
All retries fail
 ↓
CircuitBreaker counts failures
 ↓
Circuit OPEN
```

Future requests fail fast.

---

# CASE 3 → Hanging Service

```text
Payment service hangs forever
```

TimeLimiter:

```text
cuts request after timeout
```

Protects thread pool.

---

# 🔥 Why TimeLimiter Is EXTREMELY IMPORTANT

Without timeout:

```text
1000 threads waiting forever
 ↓
Tomcat thread pool exhausted
 ↓
Application dead
```

---

# 🧠 Real Production Architecture

Usually systems combine:

```text
Retry
+
CircuitBreaker
+
TimeLimiter
+
Bulkhead
+
Kafka retry
```

for full resilience.

---

# 🚨 Important Production Warning

Do NOT blindly retry:

- payments
    
- order creation
    

unless operations are:

```text
idempotent
```

Otherwise:

```text
double payment problem
```

can happen.

---

# 🔥 Recommended Payment Flow

```text
Place Order
 ↓
Try Payment
 ↓
Failure?
 ↓
PENDING
 ↓
Kafka Event
 ↓
Background Retry
 ↓
Eventually CONFIRMED
```

---

# 🎯 Interview-Ready Answer

> Retry, Circuit Breaker, and TimeLimiter are commonly combined in resilient microservices. Retry handles transient failures by retrying failed operations, TimeLimiter prevents threads from waiting indefinitely on slow services, and Circuit Breaker prevents repeated calls to unhealthy services once failure thresholds are exceeded. In Resilience4j, these patterns can be combined declaratively using annotations with fallback methods for graceful degradation.

---

# 🚀 Next Best Topics

You are now ready for:

- Bulkhead pattern
    
- Retry storm problem
    
- Idempotency in retries
    
- Kafka retry + DLT
    
- Saga pattern
    
- Distributed transaction failure handling
    
- Real e-commerce resilience architecture
    

Just tell me 👍
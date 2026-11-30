---
notion_page_id: 3f5db6aa-17a8-816b-bc7a-c650a91627cf
---
Good—now we’ll **refactor your existing services (Risk, Payment, Ledger, Order)** so they fit the **orchestrator-driven model** cleanly and safely.

We’ll keep:

- ✅ Strong consistency in critical path (sync APIs)
    
- ✅ Kafka for side effects (notifications, analytics)
    
- ❌ Remove them from controlling flow
    

---

# 🧠 🎯 FINAL TARGET

```text
Orchestrator → Risk (sync)
             → Payment (reserve/confirm/release)
             → Ledger (record)
             → Kafka (side effects only)
```

---

# 🧱 1) COMMON CHANGE (VERY IMPORTANT)

Create a **shared DTO** used by all services:

```java
@Data
public class TransferRequest {
    private String from;
    private String to;
    private BigDecimal amount;
    private String sagaId; // 🔥 add this
}
```

👉 This ensures traceability across services.

---

# 🔴 2) RISK SERVICE (Refactor)

---

## ❌ REMOVE

- KafkaListener
    
- Event publishing
    

---

## ✅ NEW CONTROLLER

```java
@RestController
@RequestMapping("/risk")
public class RiskController {

    @PostMapping("/check")
    public boolean check(@RequestBody TransferRequest req) {

        // simple rule
        return req.getAmount().intValue() < 5000;
    }
}
```

---

## 🧠 Behavior

```text
Stateless + synchronous decision
```

---

# 🟠 3) PAYMENT SERVICE (CRITICAL 🔥)

---

## 🎯 Convert to **Reservation Pattern**

---

## 📁 Controller

```java
@RestController
@RequestMapping("/payment")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService service;

    @PostMapping("/reserve")
    public boolean reserve(@RequestBody TransferRequest req) {
        return service.reserve(req);
    }

    @PostMapping("/confirm")
    public void confirm(@RequestBody TransferRequest req) {
        service.confirm(req);
    }

    @PostMapping("/release")
    public void release(@RequestBody TransferRequest req) {
        service.release(req);
    }
}
```

---

## 📁 Service

```java
@Service
public class PaymentService {

    private final Map<String, BigDecimal> reserved = new ConcurrentHashMap<>();

    public boolean reserve(TransferRequest req) {

        // simulate balance check
        if (req.getAmount().intValue() > 10000) {
            return false;
        }

        reserved.put(req.getSagaId(), req.getAmount());
        System.out.println("Reserved: " + req.getAmount());

        return true;
    }

    public void confirm(TransferRequest req) {

        BigDecimal amt = reserved.remove(req.getSagaId());

        System.out.println("Debited: " + amt);
    }

    public void release(TransferRequest req) {

        reserved.remove(req.getSagaId());

        System.out.println("Released reservation");
    }
}
```

---

## 🧠 Key Upgrade

```text
Reserve → Confirm → Release
```

✔ Prevents double debit  
✔ Enables safe rollback

---

# 🟣 4) LEDGER SERVICE

---

## ❌ REMOVE

- KafkaListener
    

---

## ✅ NEW CONTROLLER

```java
@RestController
@RequestMapping("/ledger")
public class LedgerController {

    @PostMapping("/record")
    public boolean record(@RequestBody TransferRequest req) {

        System.out.println("Ledger entry created");

        return true;
    }
}
```

---

## 🔥 ADD EVENT PUBLISHING (SIDE EFFECT)

```java
@Autowired
private KafkaTemplate<String, String> kafkaTemplate;

public boolean record(TransferRequest req) {

    // DB insert simulated
    System.out.println("Ledger recorded");

    kafkaTemplate.send("transfer.completed", req.getSagaId());

    return true;
}
```

---

# 🟢 5) ORDER SERVICE (SIMPLIFY)

---

## ❌ REMOVE

- Saga logic
    
- Kafka producers (critical path)
    

---

## ✅ Keep only:

```java
@RestController
@RequestMapping("/orders")
@RequiredArgsConstructor
public class OrderController {

    private final RestTemplate rest;

    @PostMapping
    public String create(@RequestBody TransferRequest req) {

        return rest.postForObject(
            "http://localhost:8085/transfer",
            req,
            String.class
        );
    }
}
```

---

## 🧠 Role now

```text
Entry point only
```

---

# 🔵 6) NOTIFICATION SERVICE (CHOREOGRAPHY)

---

## Kafka Consumer

```java
@KafkaListener(topics = "transfer.completed")
public void notify(String sagaId) {

    System.out.println("SMS/Email sent for: " + sagaId);
}
```

---

# 🔥 FINAL FLOW

---

## ✅ SUCCESS

```text
Client
 → Order
 → Orchestrator
 → Risk
 → Payment (reserve)
 → Ledger
 → Payment (confirm)
 → Kafka → Notification
```

---

## ❌ FAILURE

```text
Ledger fails
 → Payment (release)
 → FAILED
```

---

# 🧠 WHAT CHANGED

|Component|Before|After|
|---|---|---|
|Flow control|Kafka|Orchestrator|
|Payment|direct debit|reservation|
|Ledger|async|sync|
|Kafka|core flow|side effects|

---

# 🔥 BIG IMPROVEMENT

```text
✔ Stronger consistency
✔ Controlled execution
✔ Easier debugging
✔ Bank-grade architecture
```

---

# ⚠️ WHAT YOU MUST STILL ADD (IMPORTANT)

---

## 🔴 1. Idempotency in Payment & Ledger

```java
if (alreadyProcessed(sagaId)) return;
```

---

## 🔴 2. Timeout Handling

```text
If saga stuck → auto release payment
```

---

## 🔴 3. Circuit Breaker (Resilience4j)

Prevent cascading failures.

---

# 🧠 INTERVIEW ANSWER

> I refactored the system into a hybrid architecture where the critical transaction flow is orchestrated synchronously with reservation-based payment handling, while Kafka is used only for asynchronous side effects.

---

# 🚀 NEXT STEP (Highly Recommended)

We can now:

```text
→ Add Resilience4j (circuit breaker + retry)
→ Add Saga timeout + recovery
→ Add OpenTelemetry tracing
→ Dockerize full system
```

---

Just tell me 👍
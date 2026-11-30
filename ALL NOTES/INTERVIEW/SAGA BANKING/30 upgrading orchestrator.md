---
notion_page_id: 3f5db6aa-17a8-81d0-9adc-c35850d3a5df
---
Good move—that’s exactly how you evolve this into a **bank-grade hybrid system** 🔥  
We’ll reshape your project so:

```text
Orchestration → controls money flow (stronger consistency)
Choreography → handles side effects (scalable & async)
```

---

# 🧠 🎯 FINAL TARGET ARCHITECTURE

```mermaid
flowchart LR
    Client --> Orchestrator
    Orchestrator --> RiskService
    Orchestrator --> PaymentService
    Orchestrator --> LedgerService

    LedgerService --> DB[(Core DB)]
    DB --> Outbox
    Outbox --> Kafka

    Kafka --> NotificationService
    Kafka --> AnalyticsService
    Kafka --> AuditService
```

---

# 🧱 WHAT WILL CHANGE IN YOUR PROJECT

---

## 🔴 BEFORE (your current)

```text
Order → Kafka → Risk → Kafka → Payment → Kafka → Ledger
```

❌ Hard to control  
❌ Event timing issues  
❌ Weak consistency for critical path

---

## 🟢 AFTER (hybrid)

```text
Order → Orchestrator → Risk (sync)
                         ↓
                    Payment (sync)
                         ↓
                    Ledger (sync)
                         ↓
                  Kafka (async events)
```

---

# 🚀 STEP-BY-STEP IMPLEMENTATION

---

# 1️⃣ Create **Saga Orchestrator Service**

📁 `orchestrator-service/`

```text
com.bank.orchestrator
 ├── controller/
 ├── service/
 ├── client/
 ├── entity/
```

---

## 🧾 Controller

```java
@RestController
@RequestMapping("/transfer")
@RequiredArgsConstructor
public class TransferController {

    private final OrchestratorService service;

    @PostMapping
    public ResponseEntity<String> transfer(@RequestBody TransferRequest req) {
        return ResponseEntity.ok(service.process(req));
    }
}
```

---

# 2️⃣ Orchestrator Service (CORE 🔥)

```java
@Service
@RequiredArgsConstructor
public class OrchestratorService {

    private final RiskClient riskClient;
    private final PaymentClient paymentClient;
    private final LedgerClient ledgerClient;

    public String process(TransferRequest req) {

        // STEP 1: Risk check
        boolean riskOk = riskClient.check(req);

        if (!riskOk) {
            return "FAILED: Risk rejected";
        }

        // STEP 2: Payment
        boolean paymentOk = paymentClient.debit(req);

        if (!paymentOk) {
            return "FAILED: Payment failed";
        }

        // STEP 3: Ledger
        boolean ledgerOk = ledgerClient.record(req);

        if (!ledgerOk) {
            // 🔥 Compensation
            paymentClient.refund(req);
            return "FAILED: Ledger failed, refunded";
        }

        return "SUCCESS";
    }
}
```

---

# 3️⃣ Convert Services to **Sync APIs**

---

## 🔹 Risk Service

```java
@PostMapping("/check")
public boolean check(@RequestBody TransferRequest req) {
    return req.getAmount().intValue() < 5000;
}
```

---

## 🔹 Payment Service

```java
@PostMapping("/debit")
public boolean debit(@RequestBody TransferRequest req) {
    return true;
}

@PostMapping("/refund")
public void refund(@RequestBody TransferRequest req) {
    System.out.println("Refund done");
}
```

---

## 🔹 Ledger Service

```java
@PostMapping("/record")
public boolean record(@RequestBody TransferRequest req) {
    return true;
}
```

---

# 4️⃣ KEEP KAFKA → FOR SIDE EFFECTS ONLY

---

## Ledger publishes event

```java
kafkaTemplate.send("transfer.completed", eventJson);
```

---

## Notification Service (Choreography)

```java
@KafkaListener(topics = "transfer.completed")
public void notify(String msg) {
    System.out.println("Send SMS/Email");
}
```

---

# 🧠 CRITICAL DESIGN CHANGE

---

## BEFORE

```text
Kafka controls flow ❌
```

---

## AFTER

```text
Orchestrator controls flow ✅
Kafka broadcasts events ✅
```

---

# 🔥 ADD RESERVATION (VERY IMPORTANT)

Instead of direct debit:

---

## Payment Service

```java
@PostMapping("/reserve")
public boolean reserve(...) { }

@PostMapping("/confirm")
public void confirm(...) { }

@PostMapping("/release")
public void release(...) { }
```

---

## Orchestrator Flow

```text
Reserve → Ledger → Confirm
If fail → Release
```

---

# 🔁 FINAL FLOW

---

## ✅ SUCCESS

```text
Client
 → Orchestrator
 → Risk
 → Payment (reserve)
 → Ledger
 → Payment (confirm)
 → Kafka (event)
```

---

## ❌ FAILURE

```text
Ledger fails
 → Payment (release/refund)
 → return FAILED
```

---

# 🧠 WHY THIS IS BETTER

|Feature|Before|After|
|---|---|---|
|Control|❌|✅|
|Consistency|Weak|Stronger|
|Debugging|Hard|Easier|
|Banking-grade|❌|✅|

---

# ⚠️ TRADE-OFF

|Gain|Cost|
|---|---|
|Strong consistency|Less decoupling|
|Better control|More orchestration logic|

---

# 🧠 INTERVIEW ANSWER

> I converted the system into a hybrid model where the critical transaction flow is orchestrated synchronously for stronger consistency, while Kafka is used for asynchronous side effects like notifications and analytics.

---

# 🚀 WHAT YOU NOW HAVE

```text
Bank-grade architecture:
✔ Controlled transaction flow
✔ Strong consistency where needed
✔ Async scalability where possible
```

---

# 🔥 NEXT LEVEL (if you want)

We can now:

```text
→ Add Saga Orchestrator persistence (state machine)
→ Add retries/timeouts in orchestrator
→ Add distributed tracing
→ Deploy on Kubernetes
```

---

Just tell me 👍
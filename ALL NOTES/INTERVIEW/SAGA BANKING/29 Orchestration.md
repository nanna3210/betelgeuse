---
notion_page_id: 3f5db6aa-17a8-8119-9f1c-de767b85dfa9
---
Short answer: **they do use choreography—but very selectively.**  
For anything **money-critical**, big banks prefer **orchestration**.

Let’s clear the confusion properly 👇

---

# 🧠 🆚 Orchestration vs Choreography (Real Bank View)

|Aspect|Choreography|Orchestration|
|---|---|---|
|Control|Distributed|Central|
|Visibility|Hard|Easy|
|Debugging|Difficult|Easier|
|Compliance|Weak|Strong|
|Usage in banks|⚠️ Limited|✅ Primary|

---

# 🏦 WHAT BANKS ACTUALLY DO

## 🔴 1. Core Transactions (Money Flow)

👉 Banks **DO NOT use choreography here**

They use:

```text
Orchestrator + Strong DB transaction
```

### Why?

- Need **audit trail**
    
- Need **deterministic flow**
    
- Need **regulatory compliance**
    
- Cannot rely on “event eventually arrives”
    

---

## 🟡 2. Supporting Flows (Non-critical)

👉 Here they **DO use choreography**

Examples:

```text
Notifications
Analytics
Audit streams
Fraud monitoring
```

---

# 🔥 REAL ARCHITECTURE (WHAT BANKS USE)

```mermaid
flowchart LR
    Client --> Orchestrator
    Orchestrator --> Payment
    Payment --> Ledger
    Ledger --> DB[(Core Ledger)]

    DB --> Outbox
    Outbox --> Debezium
    Debezium --> Kafka

    Kafka --> NotificationService
    Kafka --> AnalyticsService
    Kafka --> FraudService
```

---

# 🧠 KEY IDEA (VERY IMPORTANT)

👉 Banks split system into:

---

## 🟢 Zone 1: **Strong Consistency Zone**

```text
Payment
Ledger
Core Banking
```

✔ Orchestration  
✔ ACID  
✔ Synchronous

---

## 🔵 Zone 2: **Event-Driven Zone**

```text
Notifications
Reporting
ML systems
```

✔ Choreography  
✔ Async  
✔ Eventually consistent

---

# ⚡ WHY NOT PURE CHOREOGRAPHY?

Imagine:

```text
Payment event sent
Ledger event missed ❌
```

👉 Result:

```text
Money debited but not recorded ❌❌❌
```

👉 This is **unacceptable in banking**

---

# 🔥 WHY ORCHESTRATION IS PREFERRED

👉 Orchestrator guarantees:

```text
Step-by-step control
Retry control
Timeout control
Auditability
```

---

# 🧠 WHERE CHOREOGRAPHY IS USED

Banks DO use it for:

---

## ✅ 1. Event Broadcasting

```text
transaction.completed → many services listen
```

---

## ✅ 2. Side Effects

```text
Send SMS
Update dashboard
Trigger ML model
```

---

## ✅ 3. Data Pipelines

```text
Kafka → Data lake → Analytics
```

---

# 🔥 HYBRID MODEL (MOST IMPORTANT)

👉 This is what banks ACTUALLY use:

```text
Orchestration (critical path)
+
Choreography (side effects)
```

---

# 🎯 HOW YOUR PROJECT COMPARES

👉 Your current system:

```text
Pure choreography
```

---

👉 Bank-grade system:

```text
Orchestrated saga + event-driven extensions
```

---

# 🚀 HOW TO UPGRADE YOUR SYSTEM

---

## Step 1: Add Orchestrator

```text
OrderService → SagaOrchestrator
```

---

## Step 2: Make critical calls sync

```text
Orchestrator → Payment (sync)
Orchestrator → Ledger (sync)
```

---

## Step 3: Keep Kafka for async

```text
Ledger → Kafka → Notifications
```

---

# 🧠 INTERVIEW ANSWER (IMPORTANT)

If asked:

👉 “Do banks use choreography?”

Say:

> Banks use choreography for non-critical asynchronous processes like notifications and analytics, but for core financial transactions they prefer orchestration to ensure strict control, auditability, and consistency.

---

# 🔥 GOLD LINE

> Choreography scales systems, orchestration controls them. Banks need both—but control comes first.

---

# 🚀 If you want next

I can show you:

```text
→ Convert your project into orchestrated version
→ Build Saga Orchestrator service (code)
→ Compare both with real diagrams
```

---

Just tell me 👍
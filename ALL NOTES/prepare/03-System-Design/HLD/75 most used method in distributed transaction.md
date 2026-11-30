---
notion_page_id: 3f5db6aa-17a8-8164-9190-efe9d495888e
---
Good point, Nanna 👍 — you’re right: **3PC is mostly theoretical** and very rarely implemented in production because of its complexity and inefficiency.

In **modern distributed systems and microservices**, instead of 3PC people use **event-driven, eventually consistent patterns** that are more fault-tolerant and scalable.

---

# ✅ Most Frequently Used Alternatives to 3PC

## 1. **Saga Pattern (Most Popular)**

- A long-running transaction is broken into a series of **local transactions**.
    
- Each service commits its part **independently**.
    
- If one step fails → **compensating transactions** are triggered to undo previous actions.
    

👉 Two styles:

- **Choreography (Event-driven)** → No central controller, services listen for events.
    
- **Orchestration** → A central saga orchestrator coordinates the workflow.
    

📌 Widely used in: Booking systems, payments, e-commerce.

---

## 2. **Outbox Pattern + Event Bus**

- A service writes both the **local DB change** and an **event** in the same transaction.
    
- An **event relay process** (or Kafka, RabbitMQ, etc.) picks events from the Outbox table and publishes them.
    
- Ensures DB and events are always in sync (avoids "dual-write problem").
    

📌 Common in: Systems using Kafka for reliable event distribution.

---

## 3. **Idempotency + Retries**

- Make operations **idempotent** (repeated execution has the same effect).
    
- If part of a distributed workflow fails, retries won’t cause duplicate side effects.
    

📌 Example: Payment API → calling it twice won’t charge twice.

---

## 4. **Eventual Consistency + Compensation**

- Instead of strict rollback like 2PC/3PC, we accept **temporary inconsistency**.
    
- Failed operations are compensated later (e.g., refund if payment fails).
    

📌 Fits CAP theorem: prioritize availability over strict consistency.

---

# 📊 Summary

|Approach|Consistency|Complexity|Usage Today|
|---|---|---|---|
|**2PC**|Strong|High|Rare (legacy/monolith)|
|**3PC**|Stronger|Very High|Almost never used|
|**Saga**|Eventual|Medium|⭐ Most common|
|**Outbox + Bus**|Eventual|Medium|⭐ Very common with Kafka/RabbitMQ|
|**Idempotency**|Eventual|Low|⭐ Best practice everywhere|

---

👉 So in practice:

- **3PC → replaced by Saga + Outbox**.
    
- Strong consistency (ACID) is often given up for **eventual consistency** (BASE).
    

---

Would you like me to **draw a Mermaid sequence diagram of a Saga flow** (Order → Payment → Inventory → Shipping, with rollback via compensation) so you can see how it replaces 2PC/3PC?
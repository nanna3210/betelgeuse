---
notion_page_id: 3f5db6aa-17a8-81db-99d7-f62cc8ca58b7
---
Short answer: **they don’t rely on a single pattern**. Big banks run a **layered mix** of _strongly consistent core systems_ plus _event-driven, eventually consistent services_ around them. The art is deciding **which boundary must be strict** (money movement) and which can be async (notifications, reporting).

---

# 🏦 1) Core Banking (Ledger) → **ACID / Strong Consistency**

**Pattern:**

- Single system of record (ledger)
    
- **ACID transactions** (often Oracle/DB2/Postgres)
    
- Sometimes **2PC/XA** within tightly controlled boundaries
    

**Why:**  
Money cannot be “eventually” correct. Debit/credit + ledger posting must be atomic.

**Typical flow**

```text
BEGIN TX
  debit(account A)
  credit(account B)
  write ledger entries
COMMIT
```

**Takeaway:**

> Critical funds movement is kept **inside one transactional boundary**.

---

# 🔁 2) Around the Core → **Saga (Usually Orchestrated)**

**Pattern:**

- **Saga with a central orchestrator** (not pure choreography)
    
- Steps: KYC check → limits → fraud → payments → ledger → notifications
    

**Why orchestrator?**

- Central control, timeouts, retries
    
- Easier audit/compliance
    

**Flow (simplified)**

```text
Orchestrator
  → call Risk
  → call Limits
  → call Payment (sync)
  → call Ledger (sync)
  → publish events (async)
```

**Takeaway:**

> Banks prefer **orchestration** for **control + auditability**.

---

# 🧾 3) Reliable Integration → **Outbox + CDC (Debezium)**

**Pattern:**

- **Outbox table** written in same DB transaction
    
- **CDC (Debezium)** streams changes to Kafka
    

**Why:**

- No dual-write problem
    
- Near real-time events with strong reliability
    

**Flow**

```text
DB commit (business + outbox)
  ↓
CDC reads WAL/binlog
  ↓
Kafka topics
```

**Takeaway:**

> Outbox+CDC is the **standard way** to publish events safely.

---

# 🧱 4) Service Boundaries → **CQRS + Event Sourcing (selectively)**

**Pattern:**

- **CQRS**: separate write (commands) and read (queries)
    
- **Event Sourcing** (for some domains): store events as source of truth
    

**Used for:**

- Audit-heavy domains (trades, payments history)
    
- Rebuild state, full traceability
    

**Trade-off:**  
More complexity; not used everywhere.

---

# 🔒 5) Consistency Boosters → **Reservation / Hold Pattern**

**Pattern:**

- **Reserve funds first**, then confirm or release
    

**Flow**

```text
reserve(amount)
  → run checks/saga
  → confirm OR release
```

**Why:**

- Prevents double-spend during async flows
    
- Gives “stronger feel” than pure eventual consistency
    

---

# ⚙️ 6) Messaging → **Kafka + Exactly-Once + Idempotency**

**Pattern:**

- Kafka with **transactions/EOS** where needed
    
- **Idempotent consumers** (processed_events)
    
- **Retry + DLQ**
    

**Why:**

- High throughput, resilience
    
- Safe reprocessing
    

---

# 🧭 7) Hybrid Sync/Async

**Pattern:**

- **Sync (blocking)** for critical path (Payment ↔ Ledger)
    
- **Async (events)** for side effects (notifications, analytics)
    

**Example**

```text
Order → Payment (sync)
Payment → Ledger (sync)
Ledger → Kafka (async fan-out)
```

---

# 🛡️ 8) Governance & Audit

**Pattern:**

- **Full audit trails**, immutable logs
    
- **Reconciliation jobs** (end-of-day)
    
- **Timeouts + manual intervention APIs**
    

---

# 🧠 Putting It Together (Typical Bank Design)

```mermaid
flowchart LR
  Client --> Orchestrator
  Orchestrator --> Risk
  Orchestrator --> Limits
  Orchestrator --> Payment
  Payment --> Ledger[(Core Ledger - ACID)]
  Ledger --> Outbox[(Outbox Table)]
  Outbox --> CDC[Debezium]
  CDC --> Kafka
  Kafka --> Notifications
  Kafka --> Reporting
  Orchestrator --> SagaDB[(Saga State)]
```

---

# 🧾 What Santander / HSBC / SBI–type systems typically use

- **Core ledger**: ACID DB, strict consistency
    
- **Orchestrated sagas** for multi-step flows
    
- **Outbox + Debezium (CDC)** for event publishing
    
- **Kafka** for integration at scale
    
- **Idempotency + Retry + DLQ** everywhere
    
- **Reservation/hold** for funds during async processing
    
- **CQRS/Event sourcing** in selected domains (audit-heavy)
    

---

# ⚖️ Design Principle They Follow

> **Keep money movement strongly consistent by reducing boundaries, and keep everything else scalable via events.**

---

# 🎤 Interview-ready answer

> Large banks use a hybrid architecture: strong ACID transactions for the core ledger, orchestrated sagas for cross-service workflows, and outbox+CDC (Debezium) to publish events reliably to Kafka. They combine synchronous calls for critical paths with asynchronous event-driven processing for scalability, along with idempotency, retries, and DLQ for resilience.

---

If you want, I can map **your current project → bank-grade version** step-by-step (what to merge, what to keep async).
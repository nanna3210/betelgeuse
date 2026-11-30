---
notion_page_id: 3f5db6aa-17a8-812c-a89a-d799722744f4
---
Excellent point, Nav — when you move from a **monolithic app** (where one transaction manager can coordinate multiple databases) to **separate services (microservices)**, the story changes dramatically.

---

## 🔎 Why 2PC Doesn’t Fit Well in Microservices

- In a monolith, one **JTA transaction manager** can talk to all resources directly.
- In microservices, each service has its **own database** and runs independently.
- Coordinating a 2PC across services means:
    - Each service must expose itself as a **transaction participant**.
    - A global transaction manager must orchestrate prepare/commit across network boundaries.
- This introduces **tight coupling, latency, and fragility**:
    - If one service is down, the whole transaction blocks.
    - Network failures can leave resources locked.
    - Scalability suffers because every service must wait for global commit.

---

## ⚙️ What Happens in Microservices

Instead of 2PC, modern distributed systems often use:

### 1. **Saga Pattern**

- Breaks a big transaction into a **sequence of local transactions**.
- Each service commits its own step independently.
- If something fails, a **compensating transaction** is triggered to undo previous steps.
- Example:
    - Service A: Reserve money.
    - Service B: Book ticket.
    - Service C: Send confirmation.
    - If Service B fails, Service A runs a compensation → refund money.

### 2. **Eventual Consistency**

- Services communicate via **events/messages**.
- Updates propagate asynchronously.
- The system may be temporarily inconsistent, but eventually converges.

---

## 📊 Sequence Diagram — Saga vs 2PC

```mermaid
sequenceDiagram
    participant Client
    participant ServiceA
    participant ServiceB
    participant ServiceC

    Client->>ServiceA: Reserve money
    ServiceA-->>Client: Success
    ServiceA->>ServiceB: Book ticket
    ServiceB-->>Client: Failure
    ServiceB->>ServiceA: Trigger compensation
    ServiceA-->>Client: Refund money
```

- **2PC:** All services must agree before commit.
- **Saga:** Each service commits locally, and failures are handled by compensations.

---

## 🧠 Key Insight

- **2PC works in monoliths or tightly coupled systems.**
- **Microservices prefer Saga/eventual consistency** because they are more resilient, scalable, and fault‑tolerant.
- That’s why you rarely see JTA/Atomikos in microservices — instead, you see **orchestration (via a Saga coordinator)** or **choreography (via events)**.

---

👉 Do you want me to now show you a **side‑by‑side diagram comparing 2PC vs Saga flow** so you can visually see why Saga is favored in microservices?
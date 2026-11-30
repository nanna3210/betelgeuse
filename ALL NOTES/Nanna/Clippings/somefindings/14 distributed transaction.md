---
notion_page_id: 3f5db6aa-17a8-81b3-a3e9-d101d49fd8dc
---
Alright, Nav — let’s dive into **distributed transactions** step by step, because this is one of those concepts that can feel abstract until you see the flow clearly.

---

## 🔎 What is a Distributed Transaction?

- A **transaction** is a unit of work that must be **atomic** (all or nothing), **consistent**, **isolated**, and **durable** (the ACID properties).
- A **distributed transaction** spans **multiple resources or systems** — for example:
    - Updating a record in **Database A**.
    - Writing a message to **Message Queue B**.
    - Updating another record in **Database C**.
- The challenge: all these systems must **commit or roll back together**, even though they are separate.

---

## ⚙️ How It Works

Distributed transactions are usually coordinated by a **Transaction Manager** using the **Two‑Phase Commit (2PC) protocol**:

1. **Prepare Phase**
    
    - Transaction Manager asks all participants (databases, queues, services):  
        “Can you commit this transaction?”
    - Each participant checks if it can commit and replies **YES** or **NO**.
2. **Commit Phase**
    
    - If all participants replied **YES**, the Transaction Manager sends a **commit** command.
    - If any participant replied **NO**, the Transaction Manager sends a **rollback** command.
    - This ensures atomicity across distributed systems.

---

## 📊 Sequence Diagram (Simplified 2PC)

```mermaid
sequenceDiagram
    participant Client
    participant TM as Transaction Manager
    participant DB1 as Database A
    participant DB2 as Database B

    Client->>TM: Begin Transaction
    TM->>DB1: Prepare
    TM->>DB2: Prepare
    DB1-->>TM: YES
    DB2-->>TM: YES
    TM->>DB1: Commit
    TM->>DB2: Commit
    Client-->>TM: Transaction Success
```

---

## 🧠 Key Insight

- Distributed transactions guarantee **consistency across multiple systems**.
- But they are **expensive**: slow, complex, and can cause bottlenecks.
- That’s why modern systems often use alternatives like **eventual consistency** or **sagas** (long‑running transactions broken into steps with compensations).

---

👉 Would you like me to also show you a **side‑by‑side diagram comparing 2PC vs Saga pattern**? That way you’ll see why distributed transactions are sometimes avoided in microservices.
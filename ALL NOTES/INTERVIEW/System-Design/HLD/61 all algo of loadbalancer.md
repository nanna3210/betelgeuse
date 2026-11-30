---
notion_page_id: 3f5db6aa-17a8-81ad-b187-f1584227be42
---
Perfect 👍 Let’s do both a **classification diagram** and a **sequence diagram** to clearly show **Static vs Dynamic load balancing algorithms**.

---

## 1️⃣ Mermaid **Classification Diagram**

```mermaid
flowchart TD
    LB[Load Balancing Algorithms]

    LB --> Static[Static Algorithms]
    LB --> Dynamic[Dynamic Algorithms]

    Static --> RR[Round Robin]
    Static --> WRR[Weighted Round Robin]
    Static --> IPH[IP Hash]

    Dynamic --> LC[Least Connections]
    Dynamic --> LRT[Least Response Time]
    Dynamic --> RB[Resource Based]
    Dynamic --> CH[Consistent Hashing Adaptive]

```

---

## 2️⃣ Mermaid **Sequence Diagram** (Request Flow)

Here we’ll show how a **client request passes through a load balancer** that decides differently for static and dynamic algorithms.

```mermaid
sequenceDiagram
    participant Client
    participant LB as Load Balancer
    participant S1 as Server 1
    participant S2 as Server 2
    participant S3 as Server 3

    Client->>LB: Send Request
    alt Static Algorithm (e.g. Round Robin)
        LB->>S1: Request 1 -> Server1
        LB->>S2: Request 2 -> Server2
        LB->>S3: Request 3 -> Server3
    else Dynamic Algorithm (e.g. Least Connections)
        LB->>S2: Check active connections
        LB->>S2: Forward Request (fewest connections)
    end
```

---

✅ With this, you can **see classification at a glance (flowchart)** and also **how requests are handled (sequence)**.

Do you also want me to extend the **sequence diagram** to show what happens if **10 requests** arrive in a row (so you can compare how Static vs Dynamic distributes them)?
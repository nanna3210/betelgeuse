---
notion_page_id: 3f5db6aa-17a8-8110-9f8d-dfbfd6cc3a94
---
Great question 👌 This is one of the **biggest challenges in microservices / distributed systems** because:

- Each service may have its **own database**.
    
- A **transaction** that spans across multiple services/databases is **not automatically atomic** like it is in a single DB.
    
- We need strategies to ensure **consistency** while balancing **availability and performance**.
    

---

# 🔑 Ways to Handle Distributed Transactions

## 1. **Two-Phase Commit (2PC)**

- A **coordinator** manages the transaction across all participants (databases).
    
- Steps:
    
    1. **Prepare phase** → Ask each DB: "Can you commit?"
        
    2. **Commit phase** → If all agree, commit; else rollback.
        

✅ Pros: Strong consistency.  
❌ Cons: Slow, can lock resources, single point of failure in coordinator.

👉 Rarely used in modern microservices, but supported by some DBs (e.g., XA transactions in Java with JTA).

---

## 2. **Saga Pattern (Most Common in Microservices)**

A saga is a sequence of **local transactions**. Each local transaction publishes an **event** to trigger the next. If one fails, **compensating transactions** are triggered to undo previous steps.

- **Choreography (event-based)**
    
    - No central controller. Each service listens for events and produces new ones.
        
    - Example: Order → Payment → Inventory → Shipping.
        
    - If payment fails → send "CancelOrder".
        
- **Orchestration (central controller)**
    
    - A Saga orchestrator service tells participants what to do.
        
    - Example: Orchestrator → call Payment → call Inventory → call Shipping.
        
    - If one fails, orchestrator calls compensating actions.
        

✅ Pros: Scales well, fits microservices.  
❌ Cons: More complex logic, eventual consistency.

---

## 3. **Outbox Pattern + Event Bus**

- Each service writes events to an **outbox table** in the same DB as its local transaction.
    
- A background process/event bus (e.g., Kafka) picks them up and delivers to other services.
    
- Ensures no event is lost and DB + event stream stay consistent.
    

✅ Pros: Reliable, prevents "dual writes" problem.  
❌ Cons: More moving parts, requires message broker.

---

## 4. **Idempotency & Retry**

- Make service operations **idempotent** (running them multiple times gives same result).
    
- If a distributed transaction fails mid-way, retries won’t cause duplicates.
    

---

## 5. **Compensating Transactions**

- Instead of strict rollback, perform a **logical undo**.
    
- Example: If money is deducted but order fails → issue a refund transaction.
    

---

# 📊 Comparison

|Approach|Consistency|Complexity|Use Case|
|---|---|---|---|
|**2PC**|Strong|High|Monoliths, legacy apps|
|**Saga (Choreography)**|Eventual|Medium|Decentralized microservices|
|**Saga (Orchestration)**|Eventual|Medium-High|Centralized workflow mgmt|
|**Outbox + Event Bus**|Eventual|Medium|Reliable async messaging|
|**Compensation + Retry**|Eventual|Low|Payment, booking systems|

---

## 🔧 Example in Microservices (Booking System)

- User books a ticket:
    
    1. **Booking Service** → create booking (local transaction).
        
    2. Publish `BookingCreated` event.
        
    3. **Payment Service** → reserve funds.
        
    4. If fails → publish `BookingFailed`, Booking Service cancels booking.
        

This is a **Saga with compensation**.

---

👉 Nanna, do you want me to also **draw a Mermaid sequence diagram of a Saga** (like Order → Payment → Inventory → Shipping with rollback flow) so you can visualize how compensation works?
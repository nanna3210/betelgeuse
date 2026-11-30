---
notion_page_id: 3f5db6aa-17a8-81d5-9df3-fa4cc380e058
---
The **Materialized View Pattern** is a way to **store precomputed query results** so your system can **read data fast**—instead of recalculating it every time.

---

# 🧠 Simple Idea

> Instead of querying multiple tables and doing heavy joins every time,  
> you **store the final result in a separate table (view)** and just read from it.

---

# 📊 Why You Need It

In microservices (like your banking system):

- Data is **spread across services**
    
- Joins across services are ❌ not possible
    
- Complex queries become ❌ slow
    

👉 So we create a **read-optimized view**

---

# 🏗️ How It Works

```text
[Service A] ---> Kafka ---> [View Builder] ---> [Materialized View DB]
[Service B] ---^
```

---

# 🔄 Flow (Step-by-Step)

1. Services publish events (via Kafka)
    
2. A **consumer (view builder)** listens
    
3. It **combines data**
    
4. Stores result in a **Materialized View table**
    
5. Read APIs use this table directly
    

---

# 🧾 Example (Your Banking System)

## 🎯 Requirement

> Show: “User Transactions Summary”

But data is in:

- Account Service
    
- Payment Service
    
- Transaction Service
    

---

## ❌ Without Materialized View

```sql
SELECT * FROM accounts a
JOIN payments p ON ...
JOIN transactions t ON ...
```

👉 Slow, complex, cross-service ❌

---

## ✅ With Materialized View

```sql
SELECT * FROM user_transaction_summary WHERE user_id = ?
```

👉 Fast ⚡

---

# 🗄️ Example Table

```sql
CREATE TABLE user_transaction_summary (
    user_id VARCHAR(50),
    total_balance DECIMAL,
    total_transactions INT,
    last_transaction TIMESTAMP
);
```

---

# 🧠 How It Gets Updated

### Kafka Consumer:

```java
@KafkaListener(topics = "payment-topic")
public void updateView(String message) {

    PaymentEvent event = JsonUtil.fromJson(message, PaymentEvent.class);

    // update summary table
    summaryRepository.update(...);
}
```

---

# 🔥 Key Characteristics

|Feature|Description|
|---|---|
|Precomputed|Data is already calculated|
|Read Optimized|Super fast queries|
|Eventually Consistent|Slight delay possible|
|Denormalized|Data duplicated|

---

# 🧠 Real-World Example

Think of:

- Amazon order summary page
    
- Banking dashboard
    
- Analytics dashboards
    

👉 These use **Materialized Views**

---

# ⚠️ Important Trade-Off

|Advantage|Trade-off|
|---|---|
|Fast reads ⚡|Data duplication|
|Simple queries|Eventual consistency|
|Scalable|Extra storage|

---

# 🔗 Relation with Outbox Pattern

👉 Perfect combination:

- Outbox → ensures events are reliable
    
- Materialized View → builds read model
    

---

# 🧩 Pattern Combo (VERY IMPORTANT)

```text
[Service]
   |
   v
[Outbox Table]
   |
   v
[Kafka]
   |
   v
[Materialized View Builder]
   |
   v
[Read Database]
```

---

# 🧠 Where This Fits (Architecture)

This is part of:

👉 **CQRS (Command Query Responsibility Segregation)**

- Write side → services + DB
    
- Read side → materialized view
    

---

# 🎯 Interview-Ready Answer

> The Materialized View Pattern is used to precompute and store query results in a separate read-optimized table. It is commonly used in event-driven architectures where services publish events, and a consumer builds a denormalized view for fast queries. It improves performance and scalability at the cost of eventual consistency and data duplication.

---

# 🚀 Pro-Level Insights

### ✅ Use Kafka for updates

### ✅ Use separate DB for read model

### ✅ Design for idempotency

### ✅ Handle out-of-order events

---

# 🔥 When to Use

Use it when:

- Complex joins ❌
    
- Multiple services involved
    
- High read traffic
    
- Dashboard / reporting APIs
    

---

# ❌ When NOT to Use

- Simple CRUD apps
    
- Low traffic systems
    
- Strong consistency required
    

---

# 💡 Simple Analogy

Think of it like:

👉 Excel pivot table  
Instead of recalculating → you store result

---

# 🚀 Next Step (Recommended)

Say:

👉 **“implement materialized view in my banking project”**

I’ll give:

- full code
    
- Kafka integration
    
- DB design
    
- Mermaid diagrams (as you like)
    
- interview Q&A
    

This + Outbox + Saga = 🔥 **Top 1% system design**
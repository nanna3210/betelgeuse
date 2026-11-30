---
notion_page_id: 3f5db6aa-17a8-8115-9187-ccf90bb02e32
---
# 🔥 Non-Repeatable Read — Deep Dive (Backend + Interview Ready)

Since you're using **Spring Boot + JPA + MySQL (InnoDB)** in your booking system, this is directly relevant to you, Nanna.

---

# 🧠 What is Non-Repeatable Read?

> A Non-Repeatable Read occurs when a transaction reads the **same row twice**, and another transaction modifies (UPDATE/DELETE) that row in between — causing different results.

It affects **existing rows** (not new ones — that’s Phantom Read).

---

# 📊 Mermaid Sequence Diagram

```mermaid
sequenceDiagram
    participant DB as Database (balance=1000)
    participant T1 as Transaction A
    participant T2 as Transaction B

    T1->>DB: BEGIN
    T1->>DB: SELECT balance
    DB-->>T1: 1000

    T2->>DB: BEGIN
    T2->>DB: UPDATE balance = 2000
    T2->>DB: COMMIT

    T1->>DB: SELECT balance again
    DB-->>T1: 2000 ❌

    Note over T1: Same row, different value → Non-Repeatable Read
```

---

# 🔎 Step-by-Step Example (SQL)

Initial value:

```sql
balance = 1000
```

### Transaction A

```sql
BEGIN;
SELECT balance FROM account WHERE id = 1;
-- returns 1000
```

### Transaction B

```sql
BEGIN;
UPDATE account SET balance = 2000 WHERE id = 1;
COMMIT;
```

### Transaction A again

```sql
SELECT balance FROM account WHERE id = 1;
-- returns 2000 ❌
```

💥 Same row, different value.

---

# 📌 Why It Happens?

Because isolation level is:

```sql
READ COMMITTED
```

This level:

- Prevents Dirty Reads
    
- BUT allows updates from other committed transactions to be visible immediately
    

---

# 🏗 Real Example (Your Booking System)

Imagine in your `booking-service`:

Transaction A:

- Reads seat availability = 5
    

Transaction B:

- Books 2 seats
    
- Updates availability to 3
    
- Commits
    

Transaction A:

- Checks again
    
- Now sees 3
    

Business logic may break if it expected stable data during transaction.

---

# 🔬 Technical Deep Dive (InnoDB Behavior)

In MySQL:

## 🔹 READ COMMITTED

- Each SELECT sees latest committed data
    
- No row version snapshot maintained across entire transaction
    
- So non-repeatable reads possible
    

## 🔹 REPEATABLE READ (MySQL Default 🔥)

- Uses **MVCC (Multi-Version Concurrency Control)**
    
- Creates snapshot at first SELECT
    
- Same row will always return same version
    
- Prevents non-repeatable read
    

---

# 🧱 Isolation Level Comparison

|Isolation Level|Dirty Read|Non-Repeatable|Phantom|
|---|---|---|---|
|READ UNCOMMITTED|✅|✅|✅|
|READ COMMITTED|❌|✅|✅|
|REPEATABLE READ|❌|❌|✅|
|SERIALIZABLE|❌|❌|❌|

MySQL default = **REPEATABLE READ**

So in your setup, non-repeatable reads are prevented.

---

# 🎯 Difference: Non-Repeatable vs Phantom

|Non-Repeatable|Phantom|
|---|---|
|Same row changes|New rows appear|
|UPDATE / DELETE|INSERT|
|Affects row value|Affects result set size|

---

# ⚙️ How to Set in Spring Boot

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
```

Other options:

- READ_UNCOMMITTED
    
- REPEATABLE_READ
    
- SERIALIZABLE
    

If not specified → DB default is used.

In your MySQL booking-service:  
➡ Default = REPEATABLE_READ

---

# 🚀 Performance Trade-Off

|Level|Consistency|Performance|
|---|---|---|
|READ COMMITTED|Medium|Good|
|REPEATABLE READ|Strong|Slightly slower|
|SERIALIZABLE|Strongest|Slowest|

Serializable uses range locks → high contention.

---

# 🧠 How Big Systems Handle This

- Banking → SERIALIZABLE or explicit locking
    
- E-commerce → REPEATABLE READ
    
- Analytics → READ COMMITTED
    

---

# 🧪 Interview-Ready Answer

> A Non-Repeatable Read occurs when a transaction reads the same row twice and gets different values because another transaction modified and committed that row in between. It happens in READ COMMITTED isolation level and is prevented by REPEATABLE READ and higher isolation levels.

---

# 🧠 Common & Tricky Interview Questions

1. Why does MySQL prevent non-repeatable read by default?
    
2. What is MVCC and how does it help?
    
3. Can non-repeatable read happen in REPEATABLE READ?
    
4. Does SELECT FOR UPDATE prevent it?
    
5. Difference between snapshot isolation and repeatable read?
    
6. How does Hibernate interact with isolation levels?
    
7. Can caching in JPA hide non-repeatable read?
    

---

# 🔥 Advanced Insight (Very Interview Powerful)

In MySQL InnoDB:

- REPEATABLE READ uses **Undo logs**
    
- It reconstructs older row versions
    
- Each transaction sees consistent snapshot
    

This is why MySQL’s REPEATABLE READ behaves stronger than in some other databases.

---

If you want next:

- 🔥 Phantom Read deep dive (with gap locks explanation)
    
- 🔥 MVCC internal working diagram
    
- 🔥 Isolation vs Locking (Optimistic vs Pessimistic)
    
- 🔥 How this impacts microservices + Kafka
    

Tell me what level you want to master next 😎
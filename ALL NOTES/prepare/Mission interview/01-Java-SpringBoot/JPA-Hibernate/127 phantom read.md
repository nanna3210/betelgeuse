---
notion_page_id: 3f5db6aa-17a8-8101-95c7-d9717cf56412
---
# 👻 Phantom Read — Deep Dive (Very Important for Backend Engineers)

Since you're using **MySQL (InnoDB) + Spring Boot**, this topic is directly relevant to your booking & payment systems.

---

# 🧠 What is Phantom Read?

> A Phantom Read occurs when a transaction re-executes a query returning multiple rows, and another transaction inserts (or deletes) rows that match the condition — causing the result set to change.

⚠️ It affects **result set size**, not individual row values.

---

# 📊 Mermaid Sequence Diagram

```mermaid
sequenceDiagram
    participant DB as Database
    participant T1 as Transaction A
    participant T2 as Transaction B

    T1->>DB: BEGIN
    T1->>DB: SELECT * FROM orders WHERE amount > 1000
    DB-->>T1: 5 rows

    T2->>DB: BEGIN
    T2->>DB: INSERT order(amount=1500)
    T2->>DB: COMMIT

    T1->>DB: SELECT * FROM orders WHERE amount > 1000
    DB-->>T1: 6 rows ❌

    Note over T1: New row appeared → Phantom Read
```

---

# 🔎 Step-by-Step SQL Example

Initial data:

```text
Orders:
ID | Amount
1  | 1200
2  | 1500
3  | 2000
4  | 1100
5  | 1700
```

---

### Transaction A

```sql
BEGIN;
SELECT * FROM orders WHERE amount > 1000;
-- returns 5 rows
```

---

### Transaction B

```sql
BEGIN;
INSERT INTO orders(amount) VALUES(1800);
COMMIT;
```

---

### Transaction A again

```sql
SELECT * FROM orders WHERE amount > 1000;
-- returns 6 rows ❌
```

👻 A “phantom” row appeared.

---

# 🔥 Difference From Non-Repeatable Read

|Non-Repeatable Read|Phantom Read|
|---|---|
|Same row changes|New row appears|
|UPDATE / DELETE|INSERT|
|Row value changes|Result set size changes|

---

# 🏗 Real Example (Your Booking System)

Imagine:

Transaction A:

- Checks available seats in screen 1  
    `SELECT * FROM seats WHERE status = 'AVAILABLE'`
    

Returns: 5 seats

Transaction B:

- Adds 2 more seats (admin action)
    
- Commits
    

Transaction A checks again:  
Now returns 7 seats

👻 Phantom seats appeared.

---

# 📌 Isolation Levels & Phantom Read

|Isolation Level|Phantom Possible?|
|---|---|
|READ UNCOMMITTED|✅|
|READ COMMITTED|✅|
|REPEATABLE READ|⚠️ Depends on DB|
|SERIALIZABLE|❌|

---

# 🔬 Important: MySQL Behavior (Very Interview Important)

MySQL default = **REPEATABLE READ**

BUT…

InnoDB uses:

- 🔹 MVCC
    
- 🔹 Gap Locks
    
- 🔹 Next-Key Locks
    

So phantom reads are mostly prevented even in REPEATABLE READ when using locking reads.

---

# 🧱 How MySQL Prevents Phantom Reads

When you use:

```sql
SELECT * FROM orders WHERE amount > 1000 FOR UPDATE;
```

MySQL:

- Locks the rows
    
- Also locks the “gap” between index values
    
- Prevents inserts in that range
    

This is called **Next-Key Locking**

---

# ⚙️ In Spring Boot

```java
@Transactional(isolation = Isolation.SERIALIZABLE)
```

OR use:

```java
@Lock(LockModeType.PESSIMISTIC_WRITE)
```

---

# 🚀 Performance Tradeoff

|Level|Consistency|Speed|
|---|---|---|
|READ COMMITTED|Medium|Fast|
|REPEATABLE READ|Strong|Good|
|SERIALIZABLE|Strongest|Slowest|

Serializable behaves like transactions run one by one.

---

# 🎯 Interview-Ready Answer

> A Phantom Read occurs when a transaction re-executes a query and finds new rows inserted by another committed transaction that match the query condition. It affects result set size and happens in isolation levels below SERIALIZABLE. In MySQL InnoDB, phantom reads are prevented using gap locks and next-key locking.

---

# 🧠 Advanced Interview Questions

1. Why does MySQL REPEATABLE READ behave stronger than standard definition?
    
2. What is Gap Lock?
    
3. What is Next-Key Lock?
    
4. How does MVCC help prevent phantom read?
    
5. Can phantom read happen without index?
    
6. Does SELECT without FOR UPDATE prevent phantom?
    
7. Difference between Snapshot Isolation and Serializable?
    

---

# 🏆 Real Production Insight

In high-scale systems:

- Banking → SERIALIZABLE or explicit locking
    
- E-commerce → REPEATABLE READ + business constraints
    
- Analytics → READ COMMITTED
    

---

If you want next level, Nanna:

- 🔥 MVCC Internals diagram
    
- 🔥 Gap Lock explained visually
    
- 🔥 Optimistic vs Pessimistic locking
    
- 🔥 Isolation in distributed microservices (very advanced)
    

What do we unlock next? 😎
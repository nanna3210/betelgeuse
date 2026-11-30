---
notion_page_id: 3f5db6aa-17a8-812e-9e3f-f80f1f4270e0
---
# 🔥 Dirty Read — Explained with Diagram

## 📌 What is Dirty Read?

A **Dirty Read** happens when:

> One transaction reads data that another transaction has modified but **NOT committed yet**.

If that transaction rolls back, the read data becomes invalid (dirty).

---

## 🎯 Real Example (Bank Account)

Initial balance = **1000**

---

## 📊 Step-by-Step Diagram

```text
Time →
────────────────────────────────────────────────────────

Transaction A                     Transaction B
────────────────────────────────────────────────────────
BEGIN

UPDATE balance = 500
(id = 1)
(Not committed yet)

                                   BEGIN
                                   SELECT balance
                                   → Reads 500  ❌
                                   (Dirty Read)

ROLLBACK
(balance back to 1000)

                                   B thinks balance = 500
                                   but actual = 1000
```

💥 Transaction B read uncommitted data.

That is a **Dirty Read**.

---

## 🖼 Visual Flow Diagram

```text
           +-------------------+
           |   Initial Value   |
           |   Balance = 1000  |
           +-------------------+
                    |
                    v
        +-----------------------+
        | Transaction A         |
        | Update → 500          |
        | (NOT COMMITTED)       |
        +-----------------------+
                    |
                    v
        +-----------------------+
        | Transaction B         |
        | Reads → 500 ❌        |
        +-----------------------+
                    |
                    v
        +-----------------------+
        | Transaction A         |
        | ROLLBACK              |
        | Balance → 1000        |
        +-----------------------+

Result:
B read incorrect data.
```

---

## 🧠 Why It Happens?

Because isolation level is:

```sql
READ UNCOMMITTED
```

This level allows reading uncommitted changes.

---

## 🛑 How To Prevent Dirty Read?

Use:

```sql
READ COMMITTED
```

In Spring Boot:

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
```

---

## 🏗 Real-Time Example (Your Booking System)

Imagine in your `booking-service`:

Transaction A:

- Updates seat count to 0 (but not committed)
    

Transaction B:

- Reads seat count = 0
    
- Rejects booking
    

But then Transaction A rolls back.

Now seats were actually available 😬

That’s business loss.

---

## 🧪 Isolation Levels vs Dirty Read

|Isolation Level|Dirty Read Possible?|
|---|---|
|READ UNCOMMITTED|✅ Yes|
|READ COMMITTED|❌ No|
|REPEATABLE READ|❌ No|
|SERIALIZABLE|❌ No|

MySQL default = **REPEATABLE READ**  
So dirty reads are NOT possible by default in your setup.

---

## 🎯 Interview-Ready Answer

> A Dirty Read occurs when a transaction reads data modified by another transaction that has not yet committed. If the modifying transaction rolls back, the reading transaction has read invalid data. It happens in READ UNCOMMITTED isolation level and is prevented by READ COMMITTED and above.

---

## 🧠 Common & Tricky Interview Questions

1. Does MySQL allow dirty reads by default?
    
2. What isolation level allows dirty reads?
    
3. Difference between dirty read and non-repeatable read?
    
4. Can dirty read happen in Spring Boot if DB is REPEATABLE READ?
    
5. Is dirty read possible in NoSQL databases?
    

---

If you want, I can next explain:

- Non-repeatable read with diagram
    
- Phantom read with diagram
    
- All three in one comparison diagram
    
- Or locking (optimistic vs pessimistic) in diagram
    

Tell me 👀

## 🔥 Dirty Read — Mermaid Sequence Diagram

Here’s a clean **Mermaid diagram** showing how a dirty read happens:

```mermaid
sequenceDiagram
    participant DB as Database (balance=1000)
    participant T1 as Transaction A
    participant T2 as Transaction B

    T1->>DB: BEGIN
    T1->>DB: UPDATE balance = 500 (Not Committed)

    T2->>DB: BEGIN
    T2->>DB: SELECT balance
    DB-->>T2: 500 ❌ (Dirty Read)

    T1->>DB: ROLLBACK
    DB-->>T1: balance restored to 1000

    Note over T2: T2 thinks balance = 500\nBut actual value = 1000
```

---

## 🧠 What’s Happening?

1. Initial balance = **1000**
    
2. Transaction A updates to **500** but does NOT commit
    
3. Transaction B reads **500**
    
4. Transaction A rolls back
    
5. Balance becomes **1000 again**
    
6. Transaction B read invalid data → 💥 Dirty Read
    

---

## 🚫 Prevent It With

Isolation Level:

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
```

Or at DB level:

```sql
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
```

---

Since you're using **MySQL in your Spring Boot booking-service**, dirty reads won’t happen by default because MySQL uses:

```
REPEATABLE READ
```

---

If you want, I can now show:

- 🔥 Non-repeatable read in Mermaid
    
- 🔥 Phantom read in Mermaid
    
- 🔥 All three in one comparison diagram
    
- 🔥 Isolation levels hierarchy diagram
    

Tell me what level you want to master next 😎
---
notion_page_id: 3f5db6aa-17a8-817d-a679-d26c6aaceba4
---
Great question! **Read phenomena** are problems that happen when **multiple transactions access the same data at the same time** (concurrency).

Let me explain with simple examples.

---

## What is a Read Phenomenon?

When two or more people (transactions) are reading/writing to the database **at the same time**, weird things can happen. These weird things are called **read phenomena**.

---

## The 3 Main Read Phenomena:

### 1. **Dirty Read** 💩

Reading **uncommitted** data from another transaction.

**Example:**

```
Time    Transaction A                Transaction B
────────────────────────────────────────────────────
T1      UPDATE post 
        SET title = 'New Title'
        WHERE id = 1
        (NOT committed yet!)

T2                                   SELECT title FROM post 
                                     WHERE id = 1
                                     → Gets 'New Title' ❌
                                     (reads uncommitted data!)

T3      ROLLBACK;
        (change cancelled!)

T4                                   Uses 'New Title' 
                                     but it never existed! 💥
```

**Problem:** Transaction B read data that was **never actually saved** (because A rolled back).

---

### 2. **Non-Repeatable Read** 🔄

Reading the **same data twice** in one transaction, but getting **different values**.

**Example:**

```
Time    Transaction A                Transaction B
────────────────────────────────────────────────────
T1      SELECT title FROM post 
        WHERE id = 1
        → Gets 'Java Basics'

T2                                   UPDATE post 
                                     SET title = 'Spring Boot'
                                     WHERE id = 1
                                     COMMIT;

T3      SELECT title FROM post 
        WHERE id = 1
        → Gets 'Spring Boot' ❌
        (different from T1!)
```

**Problem:** Transaction A read the same row twice and got **different results** (because B changed it in between).

---

### 3. **Phantom Read** 👻

Reading a **set of rows twice**, but getting **different number of rows**.

**Example:**

```
Time    Transaction A                      Transaction B
──────────────────────────────────────────────────────────
T1      SELECT * FROM post 
        WHERE title LIKE '%Java%'
        → Gets 5 posts

T2                                         INSERT INTO post 
                                           VALUES ('Java Advanced')
                                           COMMIT;

T3      SELECT * FROM post 
        WHERE title LIKE '%Java%'
        → Gets 6 posts ❌
        (new row appeared!)
```

**Problem:** Transaction A ran the same query twice and got **different number of rows** (a phantom row appeared).

---

## Visual Summary:

```
┌─────────────────────┬──────────────────────────────────┐
│ Read Phenomenon     │ What Happens                     │
├─────────────────────┼──────────────────────────────────┤
│ Dirty Read          │ Reading UNCOMMITTED changes      │
│                     │ (data that might be rolled back) │
├─────────────────────┼──────────────────────────────────┤
│ Non-Repeatable Read │ Same row, DIFFERENT values       │
│                     │ when read twice                  │
├─────────────────────┼──────────────────────────────────┤
│ Phantom Read        │ Same query, DIFFERENT row count  │
│                     │ when run twice                   │
└─────────────────────┴──────────────────────────────────┘
```

---

## Real-World Example: Banking

**Scenario:** You're checking your bank balance while your salary is being deposited.

### Dirty Read:

```
Your transaction: Check balance → $1000
Bank transaction: Deposit $5000 → Balance = $6000 (not committed)
Your transaction: Check balance again → $6000 (dirty read!)
Bank transaction: ROLLBACK (deposit failed!)
Your transaction: You think you have $6000, but you actually have $1000! 💥
```

### Non-Repeatable Read:

```
Your transaction: Check balance → $1000
Someone else: Withdraws $500 and commits
Your transaction: Check balance again → $500 (different!)
You: "Wait, where did my money go?" 😱
```

### Phantom Read:

```
Your transaction: Count transactions today → 5 transactions
Someone else: Makes a new transaction and commits
Your transaction: Count transactions today → 6 transactions
You: "A ghost transaction appeared!" 👻
```

---

## How to Prevent These Problems?

This is where **Transaction Isolation Levels** come in! (Different topic)

---

**Next topics related to this:**

- Transaction Isolation Levels (how to prevent these problems)
- How Spring Boot handles these by default
- Locking mechanisms (Optimistic vs Pessimistic)

**Which one would you like to learn about?** 🤔
In databases (especially **MySQL**, which you're using in your Spring Boot project), “types of reads” usually refers to **read phenomena based on transaction isolation levels**.

This is a VERY important topic for backend interviews 🔥

---

# 🧠 Why Do We Have Different Types of Reads?

Because multiple transactions run at the same time.

If one transaction modifies data while another is reading it, inconsistencies can happen.

These inconsistencies are called:

1. Dirty Read
    
2. Non-Repeatable Read
    
3. Phantom Read
    

---

# 1️⃣ Dirty Read

## 📌 What is it?

Reading **uncommitted data** from another transaction.

If the other transaction rolls back, you read invalid data 😬

---

## 🔎 Example

### Transaction A:

```sql
UPDATE account SET balance = 500 WHERE id = 1;
-- NOT COMMITTED
```

### Transaction B:

```sql
SELECT balance FROM account WHERE id = 1;
-- Reads 500
```

Now Transaction A:

```sql
ROLLBACK;
```

💥 Balance goes back to old value.

Transaction B read fake data → **Dirty Read**

---

## 🛑 Prevented by:

Isolation level: **READ COMMITTED**

---

# 2️⃣ Non-Repeatable Read

## 📌 What is it?

You read the same row twice in a transaction  
But someone else updates it in between.

So you get different values.

---

## 🔎 Example

### Transaction A:

```sql
SELECT balance FROM account WHERE id = 1;
-- Returns 1000
```

### Transaction B:

```sql
UPDATE account SET balance = 2000 WHERE id = 1;
COMMIT;
```

### Transaction A again:

```sql
SELECT balance FROM account WHERE id = 1;
-- Returns 2000
```

Same row. Different result.

That’s a **Non-Repeatable Read**.

---

## 🛑 Prevented by:

Isolation level: **REPEATABLE READ**

(MySQL default 🔥)

---

# 3️⃣ Phantom Read

## 📌 What is it?

When you read multiple rows using a condition,  
and another transaction inserts new matching rows.

So result set changes.

---

## 🔎 Example

### Transaction A:

```sql
SELECT * FROM orders WHERE amount > 1000;
-- Returns 5 rows
```

### Transaction B:

```sql
INSERT INTO orders(amount) VALUES(1500);
COMMIT;
```

### Transaction A again:

```sql
SELECT * FROM orders WHERE amount > 1000;
-- Returns 6 rows
```

👻 A new “phantom” row appears.

---

## 🛑 Prevented by:

Isolation level: **SERIALIZABLE**

---

# 🏗 Isolation Levels Summary

|Isolation Level|Dirty Read|Non-Repeatable|Phantom|
|---|---|---|---|
|READ UNCOMMITTED|✅|✅|✅|
|READ COMMITTED|❌|✅|✅|
|REPEATABLE READ|❌|❌|✅|
|SERIALIZABLE|❌|❌|❌|

---

# 💡 MySQL Default

MySQL uses:

```
REPEATABLE READ
```

So:

- No dirty reads
    
- No non-repeatable reads
    
- Phantom reads still possible (but InnoDB handles many cases using gap locks)
    

Since you're using **MySQL in your booking-service**, this is directly relevant.

---

# 🏢 Real-World Example (Your Booking System)

Imagine:

- Transaction A: checks available seats
    
- Transaction B: books a seat
    

If isolation is weak:

- Two users could book same seat
    
- System becomes inconsistent
    

Proper isolation level prevents this.

---

# 🎯 Interview-Ready Answer

> There are three major read phenomena in databases: Dirty Read, Non-Repeatable Read, and Phantom Read. They occur due to concurrent transactions and are controlled using transaction isolation levels like Read Committed, Repeatable Read, and Serializable.

---

# 🧠 Common & Tricky Interview Questions

1. What is MySQL default isolation level?
    
2. Can phantom reads happen in MySQL REPEATABLE READ?
    
3. What is the difference between non-repeatable and phantom read?
    
4. Does Spring Boot default isolation match database default?
    
5. How to set isolation level in @Transactional?
    
6. What are gap locks in InnoDB?
    
7. Which isolation level is safest but slowest?
    

---

If you want next:

- 🔥 Deep dive into isolation with Spring `@Transactional`
    
- 🔥 Locking (optimistic vs pessimistic)
    
- 🔥 How isolation relates to N+1 problem
    
- 🔥 ACID explained properly
    

Tell me what you want next 😎
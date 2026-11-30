---
notion_page_id: 3f5db6aa-17a8-81fd-9e5f-c7951fd7af1f
---
Perfect 👍 this is a very important topic! Let’s create a **clear table** of SQL **Isolation Levels** with what concurrency problems they solve and what they don’t.

---

# 🔒 SQL Isolation Levels & Concurrency Problems

|Isolation Level|Dirty Read|Non-Repeatable Read|Phantom Read|Who Solves What|
|---|---|---|---|---|
|**Read Uncommitted**|❌ Allowed|❌ Allowed|❌ Allowed|No problems solved (fastest, least safe)|
|**Read Committed**|✅ Prevented|❌ Allowed|❌ Allowed|Prevents **Dirty Reads**|
|**Repeatable Read**|✅ Prevented|✅ Prevented|❌ Allowed|Prevents **Dirty Reads** + **Non-Repeatable Reads**|
|**Serializable**|✅ Prevented|✅ Prevented|✅ Prevented|Prevents **all three problems**, strongest consistency|

---

## 🔎 Quick Explanation of Problems

1. **Dirty Read**
    
    - Transaction A reads uncommitted data from Transaction B.
        
    - If B rolls back, A read "ghost" data.
        
2. **Non-Repeatable Read**
    
    - Transaction A reads the same row twice.
        
    - Between the two reads, Transaction B updates it → results differ.
        
3. **Phantom Read**
    
    - Transaction A runs a query with a condition (e.g., `age > 30`).
        
    - Transaction B inserts new rows that satisfy this condition.
        
    - A re-runs the query and sees _new "phantom" rows_.
        

---

## 🏗️ How Databases Solve Them

- **Locks** (row locks, table locks, predicate locks)
    
- **MVCC (Multi-Version Concurrency Control)** → instead of blocking, readers see snapshots
    

---

👉 Example:

- **PostgreSQL** uses MVCC heavily (non-blocking reads).
    
- **MySQL (InnoDB)** uses a mix of MVCC + locks.
    

---

Would you like me to **draw a diagram for one problem (say Phantom Read)** so it’s crystal clear how it happens and how each isolation level handles it?
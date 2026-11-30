---
notion_page_id: 3f5db6aa-17a8-8125-8259-c61942f61186
---

Perfect 👍 Let’s structure this very clearly: all **SQL isolation levels**, the **problems they prevent**, and the **locking strategy** used by databases (like MySQL InnoDB, Oracle, PostgreSQL).

---

# 🛡️ SQL Isolation Levels & Locking Strategies

|Isolation Level|Dirty Read|Non-Repeatable Read|Phantom Read|Locking / Strategy Used|
|---|---|---|---|---|
|**READ UNCOMMITTED**|❌ Allowed|❌ Allowed|❌ Allowed|No row locks on read → can see uncommitted changes (rarely used)|
|**READ COMMITTED**|✅ Prevented|❌ Allowed|❌ Allowed|Uses **row-level shared locks** only during read, released immediately (snapshot of committed rows only)|
|**REPEATABLE READ**|✅ Prevented|✅ Prevented|❌ Allowed (in ANSI, but ✅ prevented in MySQL InnoDB using next-key locks)|Keeps **shared locks** on read rows until transaction ends + **gap locks** (InnoDB)|
|**SERIALIZABLE**|✅ Prevented|✅ Prevented|✅ Prevented|Forces **range locks** (on rows + gaps), making transactions run sequentially (as if one after another)|

---

# 🔎 Explanation of Each Level

### 1. **READ UNCOMMITTED**

- Lowest isolation level.
    
- Reads can see **uncommitted (dirty)** data.
    
- Example: Transaction A reads a value updated by Transaction B, but B rolls back → A saw invalid data.
    
- **Locking**: No lock on reads, only on writes.
    

---

### 2. **READ COMMITTED** (default in Oracle, PostgreSQL, SQL Server)

- Only committed data is visible.
    
- Prevents **dirty reads**, but **non-repeatable reads** and **phantoms** can still happen.
    
- Example: Same row read twice may give different results if another transaction commits changes in between.
    
- **Locking**: Row-level lock only while reading (released immediately).
    

---

### 3. **REPEATABLE READ** (default in MySQL InnoDB)

- Ensures same row gives **same value** if read multiple times in a transaction.
    
- Prevents dirty reads + non-repeatable reads.
    
- **Phantom reads** are possible in theory, but InnoDB prevents them using **next-key locks** (combination of row locks + gap locks).
    
- **Locking**: Row locks are held until transaction ends. Range locks may be applied to avoid phantoms.
    

---

### 4. **SERIALIZABLE**

- Strictest level.
    
- Prevents all 3 anomalies: dirty, non-repeatable, phantom.
    
- Transactions are executed as if they run **sequentially one after another**.
    
- **Locking**: Uses **range locks** on rows and gaps, blocking inserts/updates/deletes that affect the result set.
    

---

# 🧠 Visual Timeline Summary

```mermaid
flowchart TD
    A[READ UNCOMMITTED] -->|Allows Dirty Read| X1[Dirty Read Allowed]
    B[READ COMMITTED] -->|Prevents Dirty Read| X2[Dirty Read Prevented]
    B -->|Allows Non-Repeatable Read| X3[Non-Repeatable Read Allowed]
    C[REPEATABLE READ] -->|Prevents Non-Repeatable Read| X4[Non-Repeatable Read Prevented]
    C -->|Phantom Read may happen in ANSI| X5[Phantom Read Possible]
    D[SERIALIZABLE] -->|Prevents All Anomalies| X6[All Anomalies Prevented]


```

---

✅ So in **Spring Boot**:

- You can set transaction isolation using
    

```java
@Transactional(isolation = Isolation.READ_COMMITTED)
```

- And depending on the chosen isolation level, the database will apply different **locking strategies** under the hood.
    

---

👉 Nanna, do you want me to also add **Spring Boot + MySQL code examples** that explicitly show how **locking (row vs range lock)** is applied at each isolation level with queries?
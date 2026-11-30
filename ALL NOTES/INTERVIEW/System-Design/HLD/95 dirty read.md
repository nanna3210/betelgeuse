---
notion_page_id: 3f5db6aa-17a8-8190-b105-c0f8559c4e1a
---
Perfect ✅ Let’s go **step by step** and start with **Dirty Read**.

---

# 🔴 Dirty Read Problem

### 📖 Definition

A **Dirty Read** happens when a transaction **reads uncommitted changes** from another transaction.  
If the second transaction rolls back, the first transaction has read "invalid/ghost" data.

---

## ⚡ Example in MySQL (without proper isolation)

```sql
-- Transaction A (Writer)
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
-- Transaction A has not COMMITTED yet!

-- Transaction B (Reader)
START TRANSACTION;
SELECT balance FROM accounts WHERE id = 1;
-- Transaction B sees the reduced balance (-100), even though A may ROLLBACK.
```

- If **Transaction A** later executes `ROLLBACK`,  
    the `-100` never really happened.
    
- But **Transaction B** already **read the wrong balance** → **Dirty Read**.
    

---

## ✅ How to Prevent It

- Set isolation level to **READ COMMITTED** or higher.
    

```sql
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
```

This ensures Transaction B **only sees committed data**.

---

## 🖼️ Diagrammatic Explanation

```mermaid
sequenceDiagram
    participant A as Transaction A (Writer)
    participant DB as Database
    participant B as Transaction B (Reader)

    A->>DB: BEGIN TRANSACTION
    A->>DB: UPDATE balance = balance - 100
    Note over DB: Uncommitted change stored in buffer

    B->>DB: SELECT balance
    DB-->>B: Returns balance with -100 (Dirty Data)

    A->>DB: ROLLBACK
    Note over DB: Change undone, but B already read wrong value
```

---

✅ That’s **Dirty Read** explained with code + diagram.

👉 Next: Do you want me to continue with **Non-Repeatable Read** in the same style (code + diagram)?
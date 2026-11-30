---
notion_page_id: 3f5db6aa-17a8-8184-8c5c-edaa70063eb1
---
Perfect 😎 Let’s go **one by one**.

---

# 🔒 Scenario 6 — Production Deadlock Issue (With Metrics)

### 🧩 System Context

Banking-style transaction system running on **MySQL InnoDB**

**Tables involved**

- `accounts` (5 million rows)
    
- `transactions` (120 million rows)
    

Two APIs running frequently:

1. **Money Transfer API**
    
2. **Monthly Statement API**
    

---

## 🐢 Problem Observed

- Users reported **random payment failures**
    
- Error logs showed:  
    **“Deadlock found when trying to get lock; try restarting transaction”**
    

### Metrics Before Fix

|Metric|Value|
|---|---|
|Deadlocks per hour|**120–150**|
|Failed transactions|**3.2%** of requests|
|Avg API response time|**2.8 sec**|
|Peak DB CPU|**92%**|

---

## 🔍 Root Cause

Two transactions were locking tables in **different orders**:

### Transaction A (Money Transfer)

```sql
BEGIN;
UPDATE accounts SET balance = balance - 500 WHERE id = 101;  -- locks row 101
UPDATE accounts SET balance = balance + 500 WHERE id = 205;  -- waits for 205
COMMIT;
```

### Transaction B (Statement API)

```sql
BEGIN;
SELECT * FROM accounts WHERE id = 205 FOR UPDATE;  -- locks 205
SELECT * FROM accounts WHERE id = 101 FOR UPDATE;  -- waits for 101
COMMIT;
```

➡ Circular wait = **deadlock**

---

## ⚡ Optimization Steps

### ✅ 1. Standardized Lock Order

Both services changed to **always lock smaller account ID first**

```sql
-- Pseudocode logic
IF from_account < to_account
   lock from_account then to_account
ELSE
   lock to_account then from_account
```

---

### ✅ 2. Added Proper Index

Statement API was scanning rows:

```sql
CREATE INDEX idx_accounts_id ON accounts(id);
```

Reduced lock time dramatically.

---

### ✅ 3. Shortened Transaction Scope

Moved non-critical reads **outside** transaction blocks.

---

## 🚀 Results After Fix

|Metric|Before|After|
|---|---|---|
|Deadlocks per hour|120–150|**2–3**|
|Failed transactions|3.2%|**0.08%**|
|Avg API response|2.8 sec|**640 ms**|
|DB CPU usage|92%|**48%**|

---

## 🎯 Interview Power Answer

> “We had frequent deadlocks due to inconsistent row locking order across services. By standardizing lock order, indexing the lookup column, and reducing transaction scope, we reduced deadlocks from 150/hour to under 3/hour and improved API latency from nearly 3 seconds to under 700 ms.”

That answer shows:  
✔ DB internals knowledge  
✔ Locking understanding  
✔ Real production impact

---

Say **NEXT** and we’ll move to:

🚀 **Real API slowdown investigation (step-by-step debugging story with metrics)**
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md


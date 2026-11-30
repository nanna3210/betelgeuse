---
notion_page_id: 3f5db6aa-17a8-81a9-b287-c6ddc8087a59
---
Perfect, let’s cover **deadlocks in pessimistic concurrency control (PCC)** in full detail: **concept → example → MySQL/Spring Boot code → timeline diagram → solution strategies**.

---

# 🔒 Deadlocks in Pessimistic Concurrency Control

### 1. What is a Deadlock?

- A **deadlock** occurs when **two or more transactions wait for each other’s locks**, forming a cycle.
    
- In PCC, locks are **exclusive or shared** and may block other transactions.
    
- If **T1 waits for T2**, and **T2 waits for T1**, both are stuck → deadlock.
    

---

## 2. Example Scenario

**Table: accounts**

|id|balance|
|---|---|
|1|1000|
|2|2000|

Two transactions:

- **TA** wants to transfer ₹100 from account 1 → account 2
    
- **TB** wants to transfer ₹50 from account 2 → account 1
    

---

### Step-by-Step Deadlock

|Time|Transaction A (TA)|Transaction B (TB)|DB Lock State|
|---|---|---|---|
|**T1**|`SELECT * FROM account WHERE id=1 FOR UPDATE` (locks row 1)|–|Row 1 locked by TA|
|**T2**|–|`SELECT * FROM account WHERE id=2 FOR UPDATE` (locks row 2)|Row 2 locked by TB|
|**T3**|`SELECT * FROM account WHERE id=2 FOR UPDATE` (tries row 2)|–|TA blocked, waiting for row 2 (locked by TB)|
|**T4**|–|`SELECT * FROM account WHERE id=1 FOR UPDATE` (tries row 1)|TB blocked, waiting for row 1 (locked by TA)|
|→ Deadlock detected by DB (cycle T1↔T2)||||

---

## 3. MySQL Example

```sql
-- Transaction A
START TRANSACTION;
SELECT * FROM account WHERE id=1 FOR UPDATE; -- locks row 1
-- do some processing
SELECT * FROM account WHERE id=2 FOR UPDATE; -- tries row 2, blocked if TB locked it

-- Transaction B (concurrent)
START TRANSACTION;
SELECT * FROM account WHERE id=2 FOR UPDATE; -- locks row 2
SELECT * FROM account WHERE id=1 FOR UPDATE; -- tries row 1, blocked if TA locked it
```

**Deadlock outcome:** MySQL detects deadlock → aborts **one transaction** (usually the one with less work done).

---

## 4. Spring Boot (JPA + Pessimistic Lock) Example

```java
// Transaction A
@Transactional
public void transferA() {
    Account from = repo.findByIdForUpdate(1); // locks account 1
    Account to = repo.findByIdForUpdate(2);   // waits if locked
    from.setBalance(from.getBalance() - 100);
    to.setBalance(to.getBalance() + 100);
    repo.save(from);
    repo.save(to);
}

// Transaction B (concurrent)
@Transactional
public void transferB() {
    Account from = repo.findByIdForUpdate(2); // locks account 2
    Account to = repo.findByIdForUpdate(1);   // waits if locked
    from.setBalance(from.getBalance() - 50);
    to.setBalance(to.getBalance() + 50);
    repo.save(from);
    repo.save(to);
}
```

- If both run simultaneously → deadlock happens.
    
- Spring/Hibernate will throw `PessimisticLockingFailureException` when DB rolls back the victim.
    

---

## 5. Timeline Diagram (Mermaid)

```mermaid
sequenceDiagram
    participant TA as TA
    participant TB as TB
    participant DB as Database

    TA->>DB: T1: SELECT id=1 FOR UPDATE (locks row 1)
    TB->>DB: T2: SELECT id=2 FOR UPDATE (locks row 2)
    TA->>DB: T3: SELECT id=2 FOR UPDATE (blocked, row 2 locked by TB)
    TB->>DB: T4: SELECT id=1 FOR UPDATE (blocked, row 1 locked by TA)
    DB-->>TA: Deadlock detected → TA or TB aborted
    DB-->>TB: Deadlock detected → TA or TB aborted
```

---

## 6. Deadlock Detection and Resolution

1. **Detection:** DBMS periodically checks **wait-for graph** for cycles.
    
2. **Resolution:** Abort **one transaction** (victim), release locks, let other proceed.
    
3. **Retry:** Application logic retries the aborted transaction.
    

---

## 7. Deadlock Prevention Strategies

- **Lock Ordering:** Always acquire locks in the **same order** in all transactions.
    
- **Timeouts:** Set a max wait time; abort transaction if lock not acquired.
    
- **Try-Lock:** Non-blocking attempt to acquire lock; if fails, retry later.
    
- **Conservative 2PL:** Acquire all required locks upfront before processing.
    
- **Deadlock avoidance algorithms:** e.g., wait-die, wound-wait.
    

---

## 8. Summary

- Deadlocks are a **natural consequence of PCC**.
    
- DBMS detects deadlocks automatically and aborts a victim.
    
- Application must implement **retry logic**.
    
- Proper **lock ordering and transaction design** can prevent most deadlocks.
    

---

If you want, I can make a **full combined diagram with TA and TB, T1-T6 timeline, and which transaction gets aborted and retried** — that will make **deadlock behavior super clear visually**.

Do you want me to do that next?
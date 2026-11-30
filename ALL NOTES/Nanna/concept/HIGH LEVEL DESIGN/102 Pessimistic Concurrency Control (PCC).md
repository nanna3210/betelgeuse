---
notion_page_id: 3f5db6aa-17a8-81b3-9403-c3f7e9c1c12b
---

Got it 👍 — thanks for clarifying.  
You want a **full deep-dive into Pessimistic Concurrency Control (PCC)** but this time **with diagrams, examples, and coding** so it’s practical and easy to visualize.

Let’s build it step by step with **concept → example → SQL/MySQL code → Spring Boot snippet → timeline diagram**.

---

# 🔒 Pessimistic Concurrency Control (PCC)

### 1. Core Idea

- **Assumption:** Conflicts _will_ happen.
    
- **Mechanism:** Before a transaction touches data, it locks the rows/pages/tables.
    
- **Guarantee:** No two transactions can modify (or sometimes even read) the same data in conflicting ways.
    

---

## 2. Example Scenario

We’ll use a **Bank Account** table:

```sql
CREATE TABLE account (
  id INT PRIMARY KEY,
  balance DECIMAL(10,2)
);

INSERT INTO account VALUES (1, 1000.00);
```

Two transactions:

- **TA:** Withdraw ₹500 from account `id=1`.
    
- **TB:** Deposit ₹200 into account `id=1`.
    

If both run **without locks**, we may get **lost updates**.  
With **pessimistic locks**, DB ensures correctness.

---

## 3. MySQL Code with Locks

### Transaction A (TA) – Withdraw

```sql
START TRANSACTION;
SELECT balance FROM account WHERE id=1 FOR UPDATE; -- Locks row
-- balance = 1000
UPDATE account SET balance = balance - 500 WHERE id=1;
COMMIT;
```

### Transaction B (TB) – Deposit

```sql
START TRANSACTION;
SELECT balance FROM account WHERE id=1 FOR UPDATE; -- waits until TA commits
-- balance after TA commit = 500
UPDATE account SET balance = balance + 200 WHERE id=1;
COMMIT;
```

✅ Final balance = `700`.  
Without locks, you might end at `1200` or `500` (lost update anomaly).

---

## 4. Spring Boot Example (JPA + Locking)

```java
@Entity
@Table(name = "account")
public class Account {
    @Id
    private Integer id;
    private Double balance;
}
```

```java
public interface AccountRepository extends JpaRepository<Account, Integer> {

    // Pessimistic Lock (for update)
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT a FROM Account a WHERE a.id = :id")
    Account findByIdForUpdate(@Param("id") Integer id);
}
```

```java
@Service
@Transactional
public class AccountService {

    @Autowired
    private AccountRepository repo;

    public void withdraw(Integer id, double amount) {
        Account acc = repo.findByIdForUpdate(id); // acquires row-level lock
        acc.setBalance(acc.getBalance() - amount);
        repo.save(acc);
    }

    public void deposit(Integer id, double amount) {
        Account acc = repo.findByIdForUpdate(id); // waits if locked
        acc.setBalance(acc.getBalance() + amount);
        repo.save(acc);
    }
}
```

---

## 5. Timeline Diagram (Mermaid)

```mermaid
sequenceDiagram
    participant TA as Transaction A (Withdraw 500)
    participant TB as Transaction B (Deposit 200)
    participant DB as Database (with PCC)

    TA->>DB: SELECT balance FOR UPDATE (id=1)
    DB-->>TA: balance=1000 (Lock acquired)
    TB->>DB: SELECT balance FOR UPDATE (id=1)
    DB-->>TB: (Blocked - waiting for TA)
    TA->>DB: UPDATE balance = 1000 - 500
    TA->>DB: COMMIT (Releases Lock)
    DB-->>TB: Lock granted
    TB->>DB: balance=500
    TB->>DB: UPDATE balance = 500 + 200
    TB->>DB: COMMIT
    DB-->>TA: Final balance = 700
```

---

## 6. Isolation Levels via PCC (How locks work)

|Isolation Level|Lock behavior|Problem prevented|
|---|---|---|
|**READ UNCOMMITTED**|No lock on read, X lock on write|Nothing (dirty reads allowed)|
|**READ COMMITTED**|S lock on read (released immediately), X lock on write|Prevents dirty read|
|**REPEATABLE READ**|S lock held until commit, X lock until commit|Prevents dirty + non-repeatable read|
|**SERIALIZABLE**|Range/predicate locks + S/X locks|Prevents dirty, non-repeatable, phantom|

---

## 7. Key Points

- **Locks block conflicting operations.**
    
- **Deadlocks can occur** → DB detects and rolls back one transaction.
    
- **Overhead increases with contention** → keep transactions short.
    
- **Best suited for write-heavy workloads** where conflicts are common.
    

---

✅ Now you’ve got:

- **Concept** ✔️
    
- **SQL Example** ✔️
    
- **Spring Boot Example** ✔️
    
- **Timeline Diagram** ✔️
    
- **Isolation levels with lock mapping** ✔️
    

---

Would you like me to now also give you the **same style deep-dive for Optimistic Concurrency Control** so you can directly compare PCC vs OCC?
Perfect, thanks for pointing that out 🙏  
Let’s **add explicit timeline markers (T1, T2, T3, …)** so you can see exactly _when_ things happen in **Pessimistic Concurrency Control**.

---

# 🔒 Pessimistic Concurrency Control with Timeline

### Example:

- Account balance starts at `1000`.
    
- **TA** (Withdraw 500)
    
- **TB** (Deposit 200)
    

---

## ⏱ Timeline with Events

|Time|Transaction A (TA - Withdraw 500)|Transaction B (TB - Deposit 200)|DB Lock State|
|---|---|---|---|
|**T1**|`SELECT balance FOR UPDATE` (balance=1000, lock acquired)|–|Row locked by TA|
|**T2**|`UPDATE balance = 1000 - 500` (balance=500)|Waiting… tries `SELECT balance FOR UPDATE`|Still locked by TA|
|**T3**|`COMMIT` → releases lock|Still waiting|Lock released|
|**T4**|–|Now executes `SELECT balance FOR UPDATE` → balance=500, lock acquired|Row locked by TB|
|**T5**|–|`UPDATE balance = 500 + 200` (balance=700)|Locked by TB|
|**T6**|–|`COMMIT` → releases lock|No locks|

✅ **Final Balance = 700**

---

## 📊 Timeline Diagram (with T1–T6 markers)

```mermaid
sequenceDiagram
    participant TA as TA (Withdraw 500)
    participant TB as TB (Deposit 200)
    participant DB as Database

    Note over TA,TB: Initial Balance = 1000

    TA->>DB: T1: SELECT balance FOR UPDATE (id=1)
    DB-->>TA: balance=1000 (Lock acquired)

    TB->>DB: T2: SELECT balance FOR UPDATE (id=1)
    DB-->>TB: Blocked (waiting for lock)

    TA->>DB: T2: UPDATE balance = 1000 - 500
    TA->>DB: T3: COMMIT (Releases lock)

    DB-->>TB: T4: Lock granted (balance=500)

    TB->>DB: T5: UPDATE balance = 500 + 200
    TB->>DB: T6: COMMIT (Releases lock)

    Note over DB: Final Balance = 700
```

---

## 🔑 Key Points

1. At **T1**, TA acquires lock → TB is blocked.
    
2. At **T3**, TA commits and releases lock.
    
3. At **T4**, TB finally acquires lock and sees the **updated value (500)**.
    
4. Result is **serializable execution**: DB forces sequential ordering.
    

---

👉 Do you want me to **redo Optimistic Concurrency Control (OCC)** also with **T1–T6 markers** so you can compare OCC vs PCC more clearly?
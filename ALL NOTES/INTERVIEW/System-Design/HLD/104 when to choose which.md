---
notion_page_id: 3f5db6aa-17a8-818f-a4bf-ec72502c7cee
---
Perfect! Let’s make a **comprehensive guide on which locks to use in a database** with **optimistic and pessimistic approaches**, including **examples, Spring Boot code, SQL, and diagrams**.

We’ll structure it as:

1. **Overview of locking approaches**
    
2. **Optimistic Concurrency Control (OCC)**
    
3. **Pessimistic Concurrency Control (PCC)**
    
4. **Which locks to use when**
    
5. **Example with Spring Boot + MySQL**
    
6. **Timeline / sequence diagrams**
    

---

# 1️⃣ Locking Approaches Overview

|Lock Type / Approach|Purpose|Typical Use Case|DB Mechanism|
|---|---|---|---|
|**Optimistic (OCC)**|Assume conflicts are rare, validate at commit|Read-heavy workloads, low contention|Version numbers / timestamps|
|**Pessimistic (PCC)**|Assume conflicts will happen, lock rows/pages|Write-heavy workloads, high contention|Shared (S) / Exclusive (X) / Update (U) locks|

**Key:** Choose **OCC** for low conflicts, **PCC** for high chance of concurrent writes.

---

# 2️⃣ Optimistic Concurrency Control (OCC)

### How it works:

- Each row has a **version number** or **timestamp**.
    
- Transaction reads data → performs operations → checks version before commit.
    
- If the version changed in the meantime → abort and retry.
    

### Example Table

```sql
CREATE TABLE account (
  id INT PRIMARY KEY,
  balance DECIMAL(10,2),
  version INT DEFAULT 0
);
```

### SQL Example

```sql
-- Transaction TA
SELECT balance, version FROM account WHERE id=1; -- version=1
UPDATE account 
SET balance = balance - 100, version = version + 1 
WHERE id=1 AND version=1; -- only succeeds if version unchanged
```

- If **another transaction updated the same row** → `rows affected = 0` → retry.
    

---

### Spring Boot Example (Optimistic)

```java
@Entity
public class Account {
    @Id
    private Integer id;
    private Double balance;

    @Version
    private Integer version; // for optimistic locking
}
```

```java
@Service
@Transactional
public class AccountService {

    @Autowired
    private AccountRepository repo;

    public void withdraw(Integer id, double amount) {
        Account acc = repo.findById(id).orElseThrow();
        acc.setBalance(acc.getBalance() - amount);
        repo.save(acc); // will fail if version mismatch
    }
}
```

### Timeline Diagram (OCC)

```mermaid
sequenceDiagram
    participant TA as TA
    participant TB as TB
    participant DB as Database

    TA->>DB: T1: SELECT balance, version=1
    TB->>DB: T2: SELECT balance, version=1
    TA->>DB: T3: UPDATE balance=900, version=2 WHERE version=1
    DB-->>TA: Success
    TB->>DB: T4: UPDATE balance=1100, version=2 WHERE version=1
    DB-->>TB: Fail (version mismatch)
```

✅ OCC is **non-blocking**; avoids locks but requires retry logic.

---

# 3️⃣ Pessimistic Concurrency Control (PCC)

### How it works:

- Transaction **locks rows/pages/tables** before reading/updating.
    
- Other transactions **wait for lock release**.
    
- Prevents **dirty reads, non-repeatable reads, and lost updates**.
    

### SQL Example

```sql
-- Transaction TA
START TRANSACTION;
SELECT balance FROM account WHERE id=1 FOR UPDATE; -- row locked
UPDATE account SET balance = balance - 100 WHERE id=1;
COMMIT;
```

- Another transaction trying to `SELECT ... FOR UPDATE` **blocks** until TA commits.
    

---

### Spring Boot Example (Pessimistic)

```java
public interface AccountRepository extends JpaRepository<Account, Integer> {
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
        Account acc = repo.findByIdForUpdate(id); // acquires lock
        acc.setBalance(acc.getBalance() - amount);
        repo.save(acc);
    }
}
```

### Timeline Diagram (PCC)

```mermaid
sequenceDiagram
    participant TA as TA
    participant TB as TB
    participant DB as Database

    TA->>DB: T1: SELECT ... FOR UPDATE (locks row)
    TB->>DB: T2: SELECT ... FOR UPDATE (blocked)
    TA->>DB: T3: UPDATE balance
    TA->>DB: T4: COMMIT (lock released)
    DB-->>TB: T5: Lock granted, TB proceeds
```

✅ PCC **blocks conflicting transactions**, ensures serializability.

---

# 4️⃣ Which Lock to Use

|Scenario|Lock Type|Approach|
|---|---|---|
|Read-heavy, low conflict|Version column|Optimistic|
|Write-heavy, high conflict|Row-level X/U lock|Pessimistic|
|Prevent phantom reads|Range lock|Pessimistic + SERIALIZABLE|
|Read-then-update|Update lock (U)|Pessimistic|
|Distributed microservice|Distributed lock (Redis/Zookeeper)|Pessimistic / Optimistic|

**Rule of Thumb:**

- OCC → retries allowed, low contention, less blocking.
    
- PCC → avoid anomalies, high contention, ensure serializability.
    

---

# 5️⃣ Summary Table

|Feature|Optimistic|Pessimistic|
|---|---|---|
|Locks|None / version check|Row/page/table locks|
|Blocking|No|Yes|
|Deadlock|Impossible|Possible → need detection|
|Retry required|Yes, if conflict|Sometimes (deadlock victim)|
|Best for|Read-heavy, low conflicts|Write-heavy, high conflicts|

---

This covers **all details**: how to choose locking, SQL, Spring Boot code, diagrams, and timeline.

---

If you want, I can make a **single combined diagram comparing OCC vs PCC timelines side by side** with T1, T2, T3, so it’s **super clear visually which approach blocks and which retries**.

Do you want me to do that?
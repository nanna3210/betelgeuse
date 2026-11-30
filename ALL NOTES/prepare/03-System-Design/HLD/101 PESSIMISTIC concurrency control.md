# Pessimistic Concurrency Control — comprehensive details (no diagrams, no examples, no code)

Below is a complete, focused reference on **pessimistic concurrency control (PCC)**: what it is, the locking primitives it uses, how it implements SQL isolation levels, internal variants of two-phase locking, the problems it prevents, operational costs and failure modes, and practical guidance for tuning and use.

---

## 1. Core idea

**Pessimistic concurrency control** assumes conflicts will occur. Before a transaction reads or modifies data, it **acquires locks** that prevent other transactions from performing conflicting operations. Locks enforce mutual exclusion so concurrent transactions cannot produce anomalies. Locks are granted/denied by the DBMS lock manager; conflicting requests block or are queued.

---

## 2. Lock types and semantics

- **Shared lock (S)**: acquired for reading. Multiple transactions may hold shared locks concurrently on the same resource. Shared lock prevents others from getting an exclusive lock.
    
- **Exclusive lock (X)**: acquired for writing. Only one transaction may hold an exclusive lock; X prevents both S and X by others.
    
- **Update lock (U)**: an optimization for read-then-update patterns (prevents deadlocks between S→X transitions). Not present in all DBMSs.
    
- **Intention locks (IS / IX)**: hierarchical locks used at coarse granularity (database/page/table) to indicate intended finer-grain S/X locks; allow quick compatibility checks without scanning row locks.
    
- **Range lock / next-key lock / gap lock**: locks on a key range (interval between index entries) used to prevent phantom rows (inserts into a scanned range). Can be implemented as a combination of row + gap locks.
    
- **Predicate locking**: conceptual locking of the logical predicate (more general than range locks). Rare in pure form; approximated by range locks.
    
- **Schema / DDL locks** and other special lock types exist for other resources but are out of scope for row-level concurrency.
    

---

## 3. Lock granularity

- **Row-level**: finest for transactional throughput (high concurrency).
    
- **Page-level / extent-level**: intermediate; useful for clustered data but can increase contention.
    
- **Table-level**: coarse; low overhead but low concurrency.
    
- Databases may escalate (upgrade) many fine-grained locks into a coarser lock to reduce metadata overhead.
    

---

## 4. Two-Phase Locking (2PL) and variants

- **Basic 2PL**: transaction acquires locks during the growing phase and releases them during the shrinking phase. Ensures serializability.
    
- **Strict 2PL**: exclusive locks are held until transaction commit/abort; shared locks may be released earlier. Guarantees recoverability (no cascading aborts).
    
- **Rigorous 2PL** (also called strong 2PL): _all_ locks (shared + exclusive) are held until commit/abort. Simplifies recovery and ensures strict serializability.
    
- **Conservative 2PL**: transaction acquires all required locks before executing (pre-declare); prevents deadlocks at the cost of waiting for all locks to be available.
    

**Key correctness fact:** some form of 2PL (typically strict or rigorous) is the usual mechanism by which pessimistic locking implementations achieve serializability.

---

## 5. How PCC implements SQL isolation levels (mapping)

(Assume typical pessimistic implementations; exact behavior depends on DB product.)

|Isolation level|Locking strategy (reads)|Locking strategy (writes)|Anomalies prevented|
|---|--:|--:|---|
|**READ UNCOMMITTED**|Reads do not acquire S locks (or DB allows reading uncommitted); no protection|Writes take X locks but others may still read uncommitted|None (dirty reads, non-repeatable reads, phantoms possible)|
|**READ COMMITTED**|Reads acquire S locks but release them immediately after the read (short S locks)|Writes acquire X locks and keep them until commit|Prevents dirty reads; non-repeatable reads and phantoms still possible|
|**REPEATABLE READ**|Reads acquire S locks and **hold them until transaction end** (long S locks)|Writes acquire X locks and hold until commit; may also use intention locks|Prevents dirty reads and non-repeatable reads; phantoms may still occur unless range/predicate locks are used|
|**SERIALIZABLE**|Reads use range/predicate locks or full-range locks; S locks held until commit|Writes take X locks and range locks that block inserts in scanned ranges|Prevents dirty reads, non-repeatable reads, and phantom reads (full serializability)|

Notes:

- To prevent **phantom reads** under PCC, DBMS must acquire **range/predicate locks** (or next-key locks) on the scanned intervals; simple row locks are insufficient.
    
- In many implementations REPEATABLE READ + additional range locking yields the same effect as SERIALIZABLE for many workloads (e.g., InnoDB's next-key locking), but ANSI semantics distinguish them.
    

---

## 6. Lock compatibility (conceptual)

- S is compatible with other S.
    
- X is incompatible with S and X.
    
- Intention locks are compatible with compatible operations at higher hierarchy levels; they allow quick checking.  
    Databases maintain a compatibility matrix to decide whether to grant a requested lock immediately or block.
    

---

## 7. Deadlocks, detection and resolution

- **Deadlock cause**: cyclic waiting (T1 holds L1 and waits for L2; T2 holds L2 and waits for L1).
    
- **Detection**: DBMS builds a wait-for graph of blocked transactions and runs cycle detection (periodically or on demand).
    
- **Resolution**: pick a victim transaction to roll back (policy: least work done, lowest priority, timeout-based, or age-based). The rolled-back transaction should be retried by application logic.
    
- **Prevention alternatives**: lock ordering conventions, conservative 2PL (pre-locking), timeouts, or deadlock avoidance algorithms (wait-die / wound-wait) though those are less commonly visible to app developers.
    

---

## 8. Lock escalation and performance implications

- **Lock escalation**: DBMS may convert many fine-grained locks (rows/pages) into a coarser lock (table) to reduce lock-manager overhead. This increases contention and can degrade concurrency.
    
- **Performance trade-offs**:
    
    - PCC yields strong correctness guarantees but increases blocking, latency, and risk of deadlocks.
        
    - High write-contention workloads may suffer throughput degradation.
        
    - Long-running transactions (or user interaction inside transactions) magnify lock hold times and contention.
        
- **Practical mitigations**:
    
    - Keep transactions short.
        
    - Acquire locks only when necessary.
        
    - Use proper indexing so range scans lock minimal ranges.
        
    - Configure sensible lock timeouts and implement retry logic.
        

---

## 9. Recovery and durability interactions

- PCC works with transaction logging and recovery: strict/rigorous 2PL simplifies recovery because locks held to commit avoid cascading aborts and ensure recoverability (no other transaction has seen uncommitted writes).
    
- Holding exclusive locks until commit ensures other transactions cannot read dirty data that may be rolled back.
    

---

## 10. When to choose PCC (guidance)

- **Choose pessimistic locking when**:
    
    - Conflicts are frequent (high write-write contention).
        
    - The cost of rolling back and retrying is high or unacceptable.
        
    - Business rules require immediate, absolute mutual exclusion (e.g., inventory decrement, seat reservation with strict correctness).
        
- **Avoid or minimize PCC when**:
    
    - Workload is read-heavy and conflicts are rare (optimistic control typically better).
        
    - Low-latency, highly concurrent throughput is critical and occasional retries are acceptable.
        

---

## 11. Operational and application-level considerations

- Implement application retry strategies for deadlock victims and lock timeouts.
    
- Avoid holding locks during user interaction or long computations.
    
- Favor fine-grained locks (rows) over coarse ones where possible; add indexes to limit locked ranges.
    
- Monitor lock waits, deadlock rate, and lock escalation metrics; tune lock timeout, isolation level, and schema/indexes accordingly.
    

---

## 12. Relationship to serializability

- PCC via 2PL (strict or rigorous) is a standard way to **achieve serializability**: the schedule produced by 2PL is serializable.
    
- Strict 2PL also supports safe recovery (no cascading aborts) because writes are not visible until commit.
    

---

## 13. Summary (concise)

- **Pessimistic concurrency control = lock first, operate later.**
    
- It relies on shared/exclusive/intention/range locks and variants of two-phase locking to prevent anomalies.
    
- Mapping to isolation levels: READ COMMITTED (short S locks) prevents dirty reads; REPEATABLE READ (long S locks) prevents non-repeatable reads; SERIALIZABLE requires range/predicate locks to prevent phantoms.
    
- Cost: increased blocking, deadlocks, potential lock escalation; benefit: predictably strict correctness under contention.
    
- Best for high-conflict write-heavy workloads or when retries are unacceptable.
    

---

If you want, I can now supply **a compact reference table** listing, per isolation level, the exact locks typically acquired for reads and writes and the anomalies blocked — formatted plainly for pasting into notes. Would you like that?
Excellent, Nav — let’s break down **Strict 2PL vs Rigorous 2PL** and then show how you can simulate them in **Spring Boot code** with database transactions and locks.

---

## 🔑 Theory Recap

- **Strict 2PL**
    
    - **Exclusive locks** (write locks) are held until commit/abort.
    - **Shared locks** (read locks) may be released earlier.
    - Guarantees **recoverability** (no cascading aborts).
- **Rigorous 2PL**
    
    - **All locks** (shared + exclusive) are held until commit/abort.
    - Simplifies recovery.
    - Ensures **strict serializability**.

---

## 📊 Database Tables (Example)

### account

|id|name|balance|
|---|---|---|
|1|Nav|5000|
|2|Sai|3000|

---

## 🧩 Mermaid Transaction Flow Diagram

```mermaid
sequenceDiagram
    participant T1 as Transaction 1
    participant T2 as Transaction 2
    participant DB as Database

    T1->>DB: Acquire Shared Lock (read balance)
    DB-->>T1: Balance = 5000
    T2->>DB: Acquire Exclusive Lock (update balance)
    DB-->>T2: Wait (lock held by T1)

    Note over T1: Strict 2PL → releases shared lock early
    Note over T2: Rigorous 2PL → waits until commit

    T1->>DB: Commit (release lock)
    T2->>DB: Lock granted, update balance
    T2->>DB: Commit (release lock)
```

---

## ⚙️ Spring Boot Implementation

### Entity

```java
@Entity
@Table(name = "account")
public class Account {
    @Id
    private Long id;
    private String name;
    private Double balance;
}
```

### Repository

```java
public interface AccountRepository extends JpaRepository<Account, Long> {
    @Lock(LockModeType.PESSIMISTIC_READ) // Shared lock
    Optional<Account> findById(Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE) // Exclusive lock
    Optional<Account> findByIdForUpdate(Long id);
}
```

---

### Strict 2PL Simulation

```java
@Service
public class Strict2PLService {
    @Autowired
    private AccountRepository repo;

    @Transactional
    public void readBalance(Long id) {
        // Shared lock acquired
        Account acc = repo.findById(id).get();
        System.out.println("Balance: " + acc.getBalance());
        // Shared lock may be released before commit (simulated by transaction boundaries)
    }

    @Transactional
    public void updateBalance(Long id, double amount) {
        // Exclusive lock acquired
        Account acc = repo.findByIdForUpdate(id).get();
        acc.setBalance(acc.getBalance() + amount);
        repo.save(acc);
        // Exclusive lock held until commit
    }
}
```

---

### Rigorous 2PL Simulation

```java
@Service
public class Rigorous2PLService {
    @Autowired
    private AccountRepository repo;

    @Transactional
    public void readBalance(Long id) {
        // Shared lock acquired and held until commit
        Account acc = repo.findByIdForUpdate(id).get(); // force write lock
        System.out.println("Balance: " + acc.getBalance());
        // Lock not released until commit
    }

    @Transactional
    public void updateBalance(Long id, double amount) {
        // Exclusive lock acquired and held until commit
        Account acc = repo.findByIdForUpdate(id).get();
        acc.setBalance(acc.getBalance() + amount);
        repo.save(acc);
        // Lock held until commit
    }
}
```

---

## ✅ Summary

- **Strict 2PL** → shared locks can be released earlier, exclusive locks held until commit.
- **Rigorous 2PL** → all locks held until commit, stronger guarantee.
- In Spring Boot, simulate using `@Lock(PESSIMISTIC_READ)` vs `@Lock(PESSIMISTIC_WRITE)` and transaction boundaries.
- Rigorous 2PL is stricter but simplifies recovery and ensures serializability.

---

Would you like me to extend this demo with a **step‑by‑step SQL log output** (showing how Hibernate issues `SELECT ... FOR UPDATE` for rigorous 2PL vs plain `SELECT` for strict 2PL), so you can see the exact queries generated?
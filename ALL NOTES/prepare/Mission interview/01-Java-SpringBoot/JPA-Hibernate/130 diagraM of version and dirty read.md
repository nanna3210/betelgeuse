---
notion_page_id: 3f5db6aa-17a8-8181-9f56-e06fa9943a7d
---
Perfect — let’s visualize how **isolation levels** vs. **optimistic locking (`@Version`)** behave when two transactions update the same row.

---

## 🕒 Timeline Diagram

### Case 1: Using only `@Transactional` isolation (e.g., `READ_COMMITTED`)

```mermaid
sequenceDiagram
    participant T1 as Transaction 1
    participant T2 as Transaction 2
    participant DB as Database

    T1->>DB: SELECT user(id=1) → name="John", version=1
    T2->>DB: SELECT user(id=1) → name="John", version=1

    T1->>DB: UPDATE user SET name="John A"
    DB-->>T1: Commit success (version still 1)

    T2->>DB: UPDATE user SET name="John B"
    DB-->>T2: Commit success (overwrites T1)

```

➡ Result: **Last commit wins**. T1’s update is silently overwritten by T2.  
Isolation prevented dirty reads, but it did not detect the _lost update_.

---

### Case 2: With `@Version` optimistic locking

```mermaid
sequenceDiagram
    participant T1 as Transaction 1
    participant T2 as Transaction 2
    participant DB as Database

    T1->>DB: SELECT user(id=1) → name="John", version=1
    T2->>DB: SELECT user(id=1) → name="John", version=1

    T1->>DB: UPDATE user SET name="John A"
    DB-->>T1: Commit success (version=2)

    T2->>DB: UPDATE user SET name="John B" (expects version=1)
    DB-->>T2: OptimisticLockException (version mismatch)

```

➡ Result: **Conflict detected**. T2 fails because the version changed.  
You can catch the exception and retry, ensuring no silent overwrite.

---

## 📌 Why `@Version` is needed

- Isolation levels control **visibility** (what you can read during a transaction).
- `@Version` controls **conflict detection** (whether your update is still valid at commit).
- Together, they give both **consistency** and **safety against lost updates**.

---

✅ **Key takeaway**:

- Use isolation levels to tune read consistency.
- Use `@Version` to prevent lost updates.
- Without `@Version`, two transactions can overwrite each other’s changes without warning.

---

Would you like me to also show you a **diagram for pessimistic locking** (with `LockModeType.PESSIMISTIC_WRITE`) so you can compare how it blocks the second transaction up front instead of failing at commit?
---
notion_page_id: 3f5db6aa-17a8-8192-a2ee-db38e3349df1
---

Great question — this gets to the heart of why **`@Transactional` isolation levels** and **`@Version` optimistic locking** are _not interchangeable_, even though both deal with concurrency.

---

## 🔎 Isolation Levels (`@Transactional`)

- **What they do**: Control how one transaction sees changes made by other concurrent transactions.
- **Examples**:
    - `READ_COMMITTED`: Prevents dirty reads.
    - `REPEATABLE_READ`: Prevents non‑repeatable reads.
    - `SERIALIZABLE`: Prevents phantom reads by serializing access.
- **Scope**: Database engine behavior during the transaction.
- **Goal**: Define _visibility rules_ for reads/writes while the transaction is running.

👉 Isolation levels are about **how queries interact with concurrent changes**. They don’t track entity versions or detect “lost updates” automatically.

---

## 🔎 Optimistic Locking (`@Version`)

- **What it does**: Adds a version field to the entity.
- **Mechanism**:
    - Every update increments the version.
    - At commit, JPA compares the version in memory vs. DB.
    - If mismatch → `OptimisticLockException`.
- **Scope**: Entity‑level conflict detection.
- **Goal**: Prevent **lost updates** (two users overwrite each other’s changes without noticing).

👉 Optimistic locking is about **detecting conflicts at commit time**, not just controlling read visibility.

---

## 📊 Why `@Version` is needed even with isolation

- Isolation levels **don’t prevent lost updates**.  
    Example:
    1. Transaction A reads User(name="John").
    2. Transaction B reads the same User.
    3. Both update the name and commit.  
        → Last commit wins, earlier update is silently lost.
- With `@Version`, the second commit fails because the version changed.  
    → You detect the conflict and can retry or handle it.

---

## 📌 Summary

- **Isolation levels**: Control _how transactions see each other’s changes_ (visibility).
- **Optimistic locking (`@Version`)**: Detects _write conflicts_ at the entity level.
- **Pessimistic locking**: Prevents conflicts by locking rows up front.

✅ **Rule of thumb**:

- Use **isolation levels** to tune read consistency.
- Use **`@Version` optimistic locking** when you need to _detect and prevent lost updates_.
- Use **pessimistic locking** when conflicts are frequent and correctness must be guaranteed immediately.

---

Would you like me to sketch a **timeline diagram** showing two transactions updating the same row — once with isolation only, and once with `@Version` — so you can _see_ why isolation alone doesn’t catch lost updates?
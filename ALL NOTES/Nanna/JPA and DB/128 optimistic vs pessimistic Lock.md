---
notion_page_id: 3f5db6aa-17a8-81e1-a473-ec7d692cb76c
---
In JPA, **optimistic locking** and **pessimistic locking** are two concurrency control strategies that ensure data consistency when multiple transactions try to access or modify the same entity at the same time. Let’s break them down:

---

## 🔒 Optimistic Locking

- **Philosophy**: Assume conflicts are rare. Let multiple transactions read and work on the same data freely, but check for conflicts only at commit time.
- **How it works**:
    - You add a `@Version` field to your entity (usually an integer or timestamp).
    - Each time the entity is updated, the version increments.
    - When a transaction tries to commit, JPA compares the version in memory with the version in the database.
    - If they differ, it means another transaction updated the record → JPA throws an `OptimisticLockException`.
- **Example**:
    
    ```java
    @Entity
    public class User {
        @Id
        private Long id;
    
        private String name;
    
        @Version
        private Integer version;
    }
    ```
    
- **Use case**: Best for high‑read, low‑write scenarios (e.g., web apps with many readers but few concurrent updates).
- **Pros**: No database locks, better scalability.
- **Cons**: Transactions may fail at commit time, requiring retry logic. [Baeldung](https://www.baeldung.com/jpa-optimistic-locking)

---

## 🔒 Pessimistic Locking

- **Philosophy**: Assume conflicts are likely. Prevent them by locking the data as soon as it’s read.
- **How it works**:
    - When you query an entity, you explicitly request a lock mode (e.g., `LockModeType.PESSIMISTIC_WRITE`).
    - The database places a lock on the row, blocking other transactions from reading or writing until the lock is released.
- **Example**:
    
    ```java
    User user = entityManager.find(User.class, 1L, LockModeType.PESSIMISTIC_WRITE);
    ```
    
- **Use case**: Best for high‑write, high‑conflict scenarios (e.g., financial transactions, inventory systems).
- **Pros**: Prevents conflicts up front.
- **Cons**: Locks reduce concurrency, can cause deadlocks, and hurt performance. [codingshuttle.com](https://www.codingshuttle.com/spring-boot-handbook/optimistic-and-pessimistic-locking/)

---

## 📊 Comparison Table

|Aspect|Optimistic Locking|Pessimistic Locking|
|---|---|---|
|**Assumption**|Conflicts are rare|Conflicts are common|
|**Mechanism**|Version check at commit|Database row lock during transaction|
|**Annotation/Usage**|`@Version` field|`LockModeType.PESSIMISTIC_READ/WRITE`|
|**Performance**|High scalability, no locks|Lower scalability, locks block other queries|
|**Failure Mode**|`OptimisticLockException` at commit|Deadlocks or blocked transactions|
|**Best For**|Read‑heavy apps, low contention|Write‑heavy apps, high contention|

---

✅ **Key takeaway**:

- Use **optimistic locking** when you expect few conflicts and want scalability.
- Use **pessimistic locking** when conflicts are frequent and correctness must be guaranteed immediately.

---

Would you like me to also show you a **step‑by‑step transaction timeline diagram** (two users updating the same record) to visualize how optimistic vs. pessimistic locking behaves in practice?
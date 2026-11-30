---
notion_page_id: 3f5db6aa-17a8-8165-b50b-fb104628fb1b
---
Here’s a **structured syllabus** you can follow to master the nitty‑gritty of **JPA transaction management**. It’s designed to go from fundamentals to advanced details, with clear stages and rules of thumb.

---

## 📘 Syllabus: JPA Transaction Management

### 1. **Foundations**

- **Persistence Context Basics**
    - EntityManager lifecycle
    - First‑level cache (identity map)
    - Difference between `persist()`, `merge()`, `remove()`, `detach()`
- **Transactions in JPA**
    - ACID properties
    - Resource Local vs. JTA transactions
    - Role of `EntityTransaction` vs. `@Transactional`

---

### 2. **Spring Integration**

- **Spring Transaction Abstraction**
    - `PlatformTransactionManager`
    - Declarative vs. programmatic transactions
- **`@Transactional` Annotation**
    - Default behavior
    - Attributes: `propagation`, `isolation`, `timeout`, `readOnly`, `rollbackFor`
- **Transaction Boundaries**
    - Service layer vs. repository layer
    - Best practices for where to place `@Transactional`

---

### 3. **Propagation & Isolation**

- **Propagation Types**
    - `REQUIRED`, `REQUIRES_NEW`, `MANDATORY`, `SUPPORTS`, `NESTED`, etc.
    - Use cases and pitfalls
- **Isolation Levels**
    - `READ_COMMITTED`, `REPEATABLE_READ`, `SERIALIZABLE`
    - Phantom reads, dirty reads, non‑repeatable reads

---

### 4. **Persistence Context & Transactions**

- **Synchronization**
    - When persistence context is flushed
    - Automatic flush vs. manual flush
- **Lazy Loading & Transactions**
    - Common pitfalls with detached entities
    - Open Session in View pattern

---

### 5. **Advanced Topics**

- **Rollback Rules**
    - Checked vs. unchecked exceptions
    - Custom rollback conditions
- **Nested Transactions**
    - Savepoints
    - Limitations in JPA/Spring
- **Concurrency Control**
    - Optimistic vs. pessimistic locking
    - Versioning with `@Version`

---

### 6. **Testing Transactional Code**

- **Transactional Tests**
    - Rollback after test execution
    - Using `@Transactional` in test classes
- **Common Pitfalls**
    - LazyInitializationException
    - Multiple persistence contexts in tests

---

### 7. **Performance & Best Practices**

- Batch inserts/updates
- Avoiding N+1 queries
- Correct placement of transaction boundaries
- Monitoring and debugging transactions

---

## 🧠 Rules of Thumb

1. **Always define clear transaction boundaries** — usually at the service layer.
2. **Use `@Transactional` wisely** — don’t scatter it everywhere.
3. **Understand propagation** — know when a new transaction is started or joined.
4. **Match isolation level to business needs** — don’t default blindly.
5. **Test with rollback** — keep your DB clean during tests.
6. **Watch out for lazy loading** — ensure the persistence context is open when accessing lazy fields.
7. **Prefer optimistic locking** unless you truly need pessimistic locks.

---

## Suggested Learning Path

1. Start with **JPA basics** (EntityManager, persistence context).
2. Learn **Spring’s transaction abstraction** and `@Transactional`.
3. Deep dive into **propagation and isolation**.
4. Explore **advanced rollback rules and concurrency control**.
5. Practice with **integration tests**.
6. Optimize with **performance tuning and best practices**.

---

Would you like me to also create a **visual diagram of transaction propagation types** (like REQUIRED, REQUIRES_NEW, NESTED) so you can see how they interact with existing transactions step by step?
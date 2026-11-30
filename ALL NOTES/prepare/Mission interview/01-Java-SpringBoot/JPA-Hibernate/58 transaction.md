---
notion_page_id: 3f5db6aa-17a8-8186-ae68-dd20e56a819b
---
Perfect pause point 👍  
If you understand **transactions**, Hibernate suddenly stops feeling “magical” and starts feeling **predictable**.

We’re talking about **transactions in Hibernate**, and how they work (both standalone and with **Spring Framework**).

---

# 🧩 Hibernate Transactions — Deep & Clear

## 1️⃣ What is a Transaction?

A **transaction** is a group of database operations that must be executed as **one unit of work**.

👉 Either:

- **ALL succeed** → COMMIT
    
- **ANY fails** → ROLLBACK
    

---

## 🧠 ACID Properties (Interview MUST)

|Property|Meaning|
|---|---|
|Atomicity|All or nothing|
|Consistency|DB remains valid|
|Isolation|Transactions don’t interfere|
|Durability|Committed data survives crash|

Hibernate transactions are built on **database transactions (JDBC)**.

---

## 2️⃣ Why Transactions Are Mandatory in Hibernate

Hibernate **delays SQL execution** until:

- `commit()`
    
- or `flush()`
    

Without a transaction:

- No guarantee when SQL runs
    
- Partial updates possible
    
- Dirty Checking becomes dangerous
    

👉 **Hibernate without transactions = data corruption risk**

---

## 3️⃣ Hibernate Transaction Flow

```mermaid
flowchart TD
    A[Open Session] --> B[Begin Transaction]
    B --> C[Perform CRUD operations]
    C --> D{Error Occurred?}
    D -->|No| E[Commit Transaction]
    D -->|Yes| F[Rollback Transaction]
    E --> G[Flush changes to DB]
    F --> H[Discard changes]
```

---

## 4️⃣ Basic Hibernate Transaction Code

```java
Session session = sessionFactory.openSession();
Transaction tx = null;

try {
    tx = session.beginTransaction();

    User user = new User("Nanna", "nanna@mail.com");
    session.save(user);

    tx.commit();   // INSERT happens here
} catch (Exception e) {
    if (tx != null) tx.rollback();
} finally {
    session.close();
}
```

🔑 SQL is executed **at commit time**, not at `save()`.

---

## 5️⃣ Transaction + Dirty Checking (Connection)

```mermaid
sequenceDiagram
    participant App
    participant Session
    participant DB

    App->>Session: beginTransaction()
    App->>Session: get(entity)
    App->>Session: modify entity
    App->>Session: commit()
    Session->>Session: Dirty Checking
    Session->>DB: UPDATE SQL
```

👉 Dirty checking runs **inside transaction boundary**.

---

## 6️⃣ What Happens If You Skip commit()?

```java
session.beginTransaction();
user.setName("Changed");
// no commit
session.close();
```

❌ No UPDATE  
❌ Changes lost

Hibernate **does NOT auto-commit** for safety.

---

## 7️⃣ Rollback Scenario

```java
tx.begin();
session.save(user1);
session.save(user2); // fails
tx.rollback();
```

➡️ Result:

- user1 ❌ NOT saved
    
- user2 ❌ NOT saved
    

👉 Atomicity guaranteed.

---

## 8️⃣ Hibernate Transaction vs JDBC Transaction

|Aspect|JDBC|Hibernate|
|---|---|---|
|Transaction API|Connection|Transaction|
|Commit|connection.commit()|tx.commit()|
|Rollback|connection.rollback()|tx.rollback()|
|Object tracking|❌|✅|
|Dirty Checking|❌|✅|

Hibernate transaction **wraps JDBC transaction**.

---

## 9️⃣ Transactions in Spring Boot (`@Transactional`)

In real projects, you don’t manage transactions manually.

```java
@Service
@Transactional
public class OrderService {

    public void placeOrder() {
        orderRepo.save(order);
        paymentRepo.save(payment);
        // auto commit or rollback
    }
}
```

### What Spring Does:

- Opens transaction before method
    
- Commits if method succeeds
    
- Rolls back on RuntimeException
    

---

## 🔄 Spring Transaction Flow

```mermaid
flowchart TD
    A[Service Method Called] --> B[Transaction Started]
    B --> C[Hibernate Session Opened]
    C --> D[DB Operations]
    D --> E{Exception?}
    E -->|No| F[Commit]
    E -->|Yes| G[Rollback]
```

---

## 1️⃣0️⃣ Transaction Propagation (Preview)

|Propagation|Meaning|
|---|---|
|REQUIRED|Join existing or create new|
|REQUIRES_NEW|Suspend old, create new|
|SUPPORTS|Join if exists|

(We’ll deep-dive later 🔥)

---

## 🎯 Interview-Ready Summary

> Hibernate transactions define a unit of work that ensures atomicity, consistency, isolation, and durability. Hibernate delays SQL execution until transaction commit, where dirty checking detects entity changes and synchronizes them with the database. Transactions in Hibernate are built on top of JDBC transactions and are commonly managed declaratively in Spring using `@Transactional`.

---

# 📌 Common & Tricky Interview Questions

### ❓ Is transaction mandatory for SELECT?

➡️ Not strictly, but **recommended** for consistency and caching.

---

### ❓ Does `save()` hit the database immediately?

➡️ No, SQL runs at **flush/commit time**.

---

### ❓ What happens if commit is not called?

➡️ All changes are discarded.

---

### ❓ Does Hibernate auto-rollback on exception?

➡️ ❌ No (unless managed by Spring `@Transactional`).

---

### ❓ Can one transaction span multiple tables?

➡️ Yes — as long as the same DB/connection is used.

---

### ❓ Why is transaction needed even for read-only operations?

➡️ To ensure consistent reads and enable caching behavior.

---

If you want, next we can go:

- 🔥 `@Transactional` deep dive
    
- 🔥 Propagation & Isolation
    
- 🔥 Flush vs Commit (VERY tricky)
    

Just say **next** 👌
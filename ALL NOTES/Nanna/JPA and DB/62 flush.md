---
notion_page_id: 3f5db6aa-17a8-81df-b04f-e6d7027da830
---
Perfect 👍  
Now we hit a **VERY tricky but VERY important** concept:

> **Why a SELECT query can suddenly trigger an UPDATE**

This is all about **flush**, **auto-flush**, and **query execution** in **Hibernate** via **Java Persistence API**.

No `@Transactional` yet — still slow, mechanical, and honest.

---

# 🧩 Flush & Queries — Step by Step

## 1️⃣ What is FLUSH?

**Flush = synchronize in-memory changes → database**

- Hibernate compares managed entities with their snapshots
    
- Generates SQL (INSERT / UPDATE / DELETE)
    
- Executes SQL **but does NOT commit**
    

👉 **Flush ≠ Commit**

---

## 2️⃣ When Does Hibernate Flush?

Hibernate flushes in **3 situations**:

```text
1. Before transaction commit
2. Before executing a query (AUTO mode)
3. When flush() is called explicitly
```

---

## 3️⃣ Flush vs Commit (Core Difference)

|Action|Flush|Commit|
|---|---|---|
|Generates SQL|✅|✅|
|Executes SQL|✅|✅|
|Ends transaction|❌|✅|
|Rolls back possible|✅|❌|

👉 Commit **always includes a flush**

---

## 4️⃣ AUTO FLUSH — The Dangerous One 😈

Default flush mode is **AUTO**.

That means:

> Before executing a query, Hibernate ensures the database is consistent with memory.

---

## 🔥 Example: UPDATE before SELECT (Classic Trap)

```java
tx.begin();

User user = entityManager.find(User.class, 1L);
user.setName("Updated Name");

List<User> users =
    entityManager
        .createQuery("SELECT u FROM User u", User.class)
        .getResultList();

tx.commit();
```

### ❓ Question

Why did Hibernate execute UPDATE **before** SELECT?

---

## 🔄 What Hibernate Actually Does

```mermaid
flowchart TD
    A[Transaction started]
    B[Entity loaded]
    C[Entity modified in memory]
    D[Query requested]
    E[Auto flush triggered]
    F[Update SQL executed]
    G[Select SQL executed]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
```

👉 Hibernate thinks:

> “If I run a SELECT now, it must see the latest state.”

So it **flushes first**.

---

## 5️⃣ Why Auto Flush Exists (Important Reason)

Without auto-flush:

```text
Memory says: name = "Updated"
Database says: name = "Old"
```

A query would return **wrong data**.

Hibernate prefers **consistency over surprise**.

---

## 6️⃣ Explicit flush()

```java
entityManager.flush();
```

### What it does

- Forces SQL execution immediately
    
- Keeps transaction open
    
- Can still rollback later
    

```mermaid
flowchart TD
    A[Flush called]
    B[Dirty checking]
    C[SQL executed]
    D[Transaction still active]

    A --> B
    B --> C
    C --> D
```

---

## 7️⃣ Flush WITHOUT Commit

```java
tx.begin();

user.setName("Temp Name");
entityManager.flush();

tx.rollback();
```

### Result

❌ Database NOT updated  
Why? Because rollback cancels it.

---

## 8️⃣ Flush Modes (Just Conceptual for Now)

|Mode|Behavior|
|---|---|
|AUTO|Flush before queries|
|COMMIT|Flush only at commit|
|MANUAL|Flush only when called|

(Default is AUTO)

---

## 🧠 Mental Model (Lock This In)

```text
Change entity
   ↓
Hibernate remembers change
   ↓
Query happens
   ↓
AUTO flush runs
   ↓
SQL executes
```

👉 **Flush happens to protect query correctness**

---

## 🎯 Interview-Ready Summary

> Hibernate flushes the persistence context to synchronize in-memory entity changes with the database. In AUTO flush mode, Hibernate automatically flushes before executing a query to ensure query consistency. Flush executes SQL but does not commit the transaction, whereas commit ends the transaction and makes changes permanent.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why does UPDATE execute before SELECT?

➡️ Because auto-flush runs before query execution.

---

### ❓ Does flush commit the transaction?

➡️ ❌ No.

---

### ❓ Can flush be rolled back?

➡️ ✅ Yes, until commit.

---

### ❓ Is flush mandatory?

➡️ Hibernate flushes automatically when needed.

---

### ❓ Can a SELECT cause a flush?

➡️ ✅ Yes (AUTO flush mode).

---

### ❓ Why is flush needed at all?

➡️ To keep database state consistent with in-memory state.

---

## 🧭 What Comes NEXT (Still Step-by-Step)

Next logical step (and last before `@Transactional`):

👉 **FlushMode.AUTO vs COMMIT vs MANUAL**  
(when and how to control this behavior)

Say **“next”** when ready 👍
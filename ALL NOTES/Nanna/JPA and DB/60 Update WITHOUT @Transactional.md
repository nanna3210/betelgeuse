---
notion_page_id: 3f5db6aa-17a8-81c3-ad6f-cd6a78e6cf78
---
🔥 This is a **VERY sharp question**, and you’re asking it at the _exact right time_.

Let’s go **slow, mechanical, and honest** — no Spring magic yet.

We are talking about **update behavior WITHOUT `@Transactional`** using **Java Persistence API** with **Hibernate** (and optionally Spring in the background).

---

# 🧩 Update WITHOUT `@Transactional` — What REALLY Happens

## First: The Golden Rule (Lock This In)

> **NO TRANSACTION = NO GUARANTEED UPDATE**

Hibernate/JPA **will NOT auto-commit updates just because you changed an object**.

---

## Case 1️⃣ — Pure JPA (NO Spring)

```java
EntityManager em = emf.createEntityManager();

User user = em.find(User.class, 1L);
user.setName("Updated");

em.close();
```

### ❓ Will this UPDATE the DB?

❌ **NO**

### Why?

```mermaid
flowchart TD
    A[EntityManager created]
    B[Find entity]
    C[Entity becomes managed]
    D[Entity modified]
    E[No transaction active]
    F[No flush happens]
    G[No SQL executed]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
```

### Explanation

- `find()` works (SELECT is allowed)
    
- Entity becomes **managed**
    
- You modify the object
    
- ❌ No transaction
    
- ❌ No flush
    
- ❌ No commit
    
- ❌ UPDATE never happens
    

Hibernate **refuses** to write without a transaction.

---

## Case 2️⃣ — Explicit Transaction (Works)

```java
EntityManager em = emf.createEntityManager();
EntityTransaction tx = em.getTransaction();

tx.begin();

User user = em.find(User.class, 1L);
user.setName("Updated");

tx.commit();
em.close();
```

### ✔ Works because:

```mermaid
flowchart TD
    A[tx.begin] --> B[DB transaction started]
    B --> C[Entity managed]
    C --> D[Dirty checking]
    D --> E[flush]
    E --> F[UPDATE SQL]
    F --> G[commit]
```

---

## Case 3️⃣ — Spring, BUT NO `@Transactional`

```java
public void updateName(Long id) {
    User user = entityManager.find(User.class, id);
    user.setName("Updated");
}
```

### ❓ Will this update the DB?

⚠️ **MOST OF THE TIME: NO**

### Why?

```mermaid
flowchart TD
    A[EntityManager created]
    B[Entity is fetched]
    C[Entity becomes managed]
    D[Entity state changed]
    E[No active transaction]
    F[No flush occurs]
    G[No SQL executed]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
```

Spring:

- Injects EntityManager
    
- Opens persistence context
    
- ❌ Does NOT start a transaction
    
- ❌ Does NOT commit
    
- ❌ Changes are discarded
    

---

## ❗ Important Confusion Point

> “But my UPDATE worked once without `@Transactional`”

### Why this SOMETIMES happens:

- Auto-flush triggered by another query
    
- DB auto-commit (not reliable)
    
- Provider-specific behavior
    

🚨 **This is accidental behavior, NOT guaranteed**

---

## Case 4️⃣ — `merge()` WITHOUT Transaction

```java
User managedUser = entityManager.merge(detachedUser);
```

### ❓ Does this UPDATE the DB?

❌ **NO**

```mermaid
flowchart LR
    A[Detached entity]
    B[State copied to context]
    C[Managed copy exists]
    D[No active transaction]
    E[No flush happens]
    F[No database update]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
```

`merge()`:

- Copies state into persistence context
    
- Still needs **transaction + commit**
    

---

## Case 5️⃣ — `flush()` WITHOUT Transaction

```java
entityManager.flush();
```

### ❓ Will this help?

❌ No

Why?

- Flush synchronizes with DB
    
- DB **rejects write without transaction**
    
- JPA spec requires transaction for write ops
    

---

## ✅ When UPDATE IS GUARANTEED

|Condition|Update Happens?|
|---|---|
|Managed entity|❌ Alone is not enough|
|Dirty checking|❌ Needs transaction|
|flush()|❌ Needs transaction|
|commit()|✅ YES|
|`@Transactional`|✅ YES|

---

## 🧠 The Real Mental Model

```text
Object change
   ↓
Dirty checking
   ↓
FLUSH (needs tx)
   ↓
COMMIT (ends tx)
```

❌ Remove **any one** → update does not happen.

---

## 🎯 Interview-Ready Answer

> Without `@Transactional`, Hibernate does not guarantee updates because SQL execution requires an active transaction. Even if an entity is managed and modified, Hibernate will not flush changes to the database without a transaction boundary. Updates only occur during flush, which is triggered by commit or an active transaction.

---

# 📌 Common & Tricky Interview Questions

### ❓ Can SELECT run without transaction?

➡️ Yes (but consistency is not guaranteed).

---

### ❓ Can UPDATE run without transaction?

➡️ ❌ No (JPA spec disallows it).

---

### ❓ Does merge() auto-update DB?

➡️ ❌ No, it still requires commit.

---

### ❓ Why does Hibernate delay SQL?

➡️ To optimize batching and dirty checking.

---

### ❓ Why does Spring require `@Transactional`?

➡️ To define a **clear transaction boundary**.

---

### 🔜 What’s the NEXT micro-step (still slow)?

Next we should unpack:  
👉 **`flush()` vs `commit()` vs `auto-flush`**  
This is the final missing puzzle before `@Transactional`.

Say **“next”** when ready 👌
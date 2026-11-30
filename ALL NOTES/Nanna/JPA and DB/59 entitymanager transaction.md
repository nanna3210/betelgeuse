---
notion_page_id: 3f5db6aa-17a8-8112-a77a-d4c0fbfa34d3
---
Excellent question — this is a **senior-level Hibernate / JPA topic** 👍  
Once you understand this, Spring + Hibernate becomes crystal clear.

We’ll talk about using **EntityManager instead of Session** in **Hibernate** via **Java Persistence API**, usually inside **Spring Framework**.

---

# 🧩 Using EntityManager Instead of Session

## 1️⃣ Why EntityManager Exists

`EntityManager` is part of **JPA (standard specification)**.  
`Session` is **Hibernate-specific**.

👉 Spring prefers **EntityManager** so your code is:

- Vendor-independent
    
- Portable
    
- Standardized
    

Hibernate is just **one JPA implementation**.

---

## 🔄 Session vs EntityManager (Big Picture)

```mermaid
flowchart LR
    A[Application Code] --> B[EntityManager]
    B --> C[JPA Specification]
    C --> D[Hibernate Implementation]
    D --> E[JDBC]
    E --> F[Database]
```

If you use `Session` directly → you couple your app to Hibernate.

---

## 2️⃣ Entity Lifecycle with EntityManager

Same lifecycle, different method names.

```mermaid
flowchart LR
    A[Transient] -->|persist| B[Managed]
    B -->|detach| C[Detached]
    C -->|merge| B
    B -->|remove| D[Removed]
```

|Session|EntityManager|
|---|---|
|save()|persist()|
|update()|merge()|
|delete()|remove()|
|get()|find()|

---

## 3️⃣ Basic EntityManager Transaction Example

### Without Spring (Pure JPA)

```java
EntityManager em = emf.createEntityManager();
EntityTransaction tx = em.getTransaction();

try {
    tx.begin();

    User user = new User("Nanna");
    em.persist(user);

    tx.commit();
} catch (Exception e) {
    tx.rollback();
} finally {
    em.close();
}
```

SQL runs at `commit()`.

---

## 4️⃣ EntityManager with Spring Boot (Real World)

### Injection

```java
@PersistenceContext
private EntityManager entityManager;
```

### Usage

```java
@Transactional
public void createUser() {
    User user = new User("Nanna");
    entityManager.persist(user);
}
```

✔ No manual transaction handling  
✔ Spring manages Session under the hood

---

## 🔁 Where Is Session Now?

Even when you use EntityManager:

```java
EntityManager
   ↓
Hibernate Session (wrapped)
   ↓
JDBC Connection
```

👉 Hibernate **still uses Session internally**.

---

## 5️⃣ Dirty Checking with EntityManager

```java
@Transactional
public void updateName(Long id) {
    User user = entityManager.find(User.class, id);
    user.setName("Updated");
}
```

No `merge()`, no `update()` — still works.

Why?

- Entity is **managed**
    
- Dirty checking at commit
    

---

## 6️⃣ Detach & Merge (VERY TRICKY)

### Detach

```java
entityManager.detach(user);
```

Now changes won’t be saved.

---

### Merge

```java
User managedUser = entityManager.merge(detachedUser);
```

⚠ Important:

- `merge()` returns a **new managed instance**
    
- Detached object remains detached
    

---

## 7️⃣ Flush vs Commit with EntityManager

```java
entityManager.flush(); // Executes SQL
```

|Method|Effect|
|---|---|
|flush()|Syncs SQL|
|commit()|Flush + end transaction|

---

## 8️⃣ When Should You Use Session Directly?

Use **Session** only when:

- You need Hibernate-only features
    
- Performance tuning at low level
    
- Legacy Hibernate APIs
    

Otherwise → **EntityManager is recommended**.

---

## 🧑‍💼 Interview-Ready Summary

> EntityManager is the JPA-standard interface used to manage entity lifecycle and transactions. Hibernate implements JPA internally using Session. When using EntityManager in Spring, Hibernate Session is still used under the hood. EntityManager provides portability and vendor independence while supporting features like dirty checking, caching, and transactions.

---

# 📌 Common & Tricky Interview Questions

### ❓ Is EntityManager slower than Session?

➡️ No. It’s just an abstraction.

---

### ❓ Does EntityManager eliminate Hibernate?

➡️ No. Hibernate is still the implementation.

---

### ❓ Difference between persist and merge?

➡️ persist → new entity  
➡️ merge → detached entity

---

### ❓ Can EntityManager work without transactions?

➡️ Writes ❌, Reads ⚠️ (not recommended)

---

### ❓ Why does merge return a new object?

➡️ To keep persistence context consistent.

---

### ❓ What happens if you call persist twice?

➡️ Exception — entity already managed.

---

### 🔥 Next Logical Topic

Next we should do **Flush vs Commit vs Auto-Flush** — this is where many interviews get tricky.

Say **“next”** when ready 🚀
---
notion_page_id: 3f5db6aa-17a8-818a-9458-eca609074e12
---
Alright 👍 let’s reset cleanly and do this **properly and calmly**.

You said **“HIBERNATE QUERY”**, so we’ll cover **querying in Hibernate/JPA step by step**, without rushing, and **without breaking Mermaid again** 😄  
We’ll stay **slow, conceptual, and interview-safe**.

We are talking about querying using **Hibernate** through **Java Persistence API**.

---

# 🧩 Hibernate Query — Step-by-Step

Hibernate supports **4 main ways** to query the database.

```text
1. EntityManager find (by primary key)
2. JPQL (Hibernate Query Language style)
3. Criteria API (type-safe)
4. Native SQL
```

We will go **in this exact order**.

---

## 1️⃣ `find` — The Simplest Hibernate Query

This is **NOT SQL**.  
It fetches by **primary key only**.

```java
User user = entityManager.find(User.class, 1L);
```

### What it does

- Looks in **first-level cache**
    
- If not found → hits DB
    
- Returns **managed entity**
    

---

### Flow (Mermaid SAFE)

```mermaid
flowchart TD
    A[Request entity by id]
    B[Check persistence context]
    C[Hit database if needed]
    D[Return managed entity]

    A --> B
    B --> C
    C --> D
```

✅ Uses primary key  
❌ Cannot query by name, email, etc.

---

## 2️⃣ JPQL — Hibernate’s Most Important Query Language

JPQL is **object-oriented**, not table-oriented.

### ❌ SQL (table-based)

```sql
SELECT * FROM users WHERE email = 'a@b.com';
```

### ✅ JPQL (entity-based)

```java
SELECT u FROM User u WHERE u.email = :email
```

---

### Example JPQL Query

```java
List<User> users =
    entityManager
        .createQuery(
            "SELECT u FROM User u WHERE u.name = :name",
            User.class
        )
        .setParameter("name", "Nanna")
        .getResultList();
```

### Key Rules

- Use **Entity name**, not table name
    
- Use **field names**, not column names
    
- Case-sensitive for fields
    

---

### JPQL Execution Flow

```mermaid
flowchart TD
    A[JPQL string]
    B[Hibernate parses query]
    C[SQL generated]
    D[Database execution]
    E[Entities returned]

    A --> B
    B --> C
    C --> D
    D --> E
```

---

## 3️⃣ JPQL Single Result

```java
User user =
    entityManager
        .createQuery(
            "SELECT u FROM User u WHERE u.email = :email",
            User.class
        )
        .setParameter("email", "nanna@mail.com")
        .getSingleResult();
```

⚠ Throws exception if:

- No result
    
- More than one result
    

---

## 4️⃣ Criteria API — Type-Safe Queries

Used when queries are **dynamic**.

```java
CriteriaBuilder cb = entityManager.getCriteriaBuilder();
CriteriaQuery<User> cq = cb.createQuery(User.class);
Root<User> root = cq.from(User.class);

cq.select(root)
  .where(cb.equal(root.get("name"), "Nanna"));

List<User> users = entityManager.createQuery(cq).getResultList();
```

### Why it exists

- Compile-time safety
    
- Dynamic conditions
    
- No string-based JPQL
    

❌ Verbose  
✅ Safe for complex filters

---

## 5️⃣ Native SQL Query

Used when:

- Complex joins
    
- DB-specific features
    
- Performance tuning
    

```java
List<User> users =
    entityManager
        .createNativeQuery(
            "SELECT * FROM users WHERE status = 'ACTIVE'",
            User.class
        )
        .getResultList();
```

Hibernate:

- Executes SQL directly
    
- Maps result to entity
    

---

## 🧠 Query Comparison (Important)

|Method|Uses SQL?|Uses Entity?|Type-safe|
|---|---|---|---|
|find|❌|✅|✅|
|JPQL|❌|✅|❌|
|Criteria|❌|✅|✅|
|Native|✅|❌|❌|

---

## 🧑‍💼 Real-World Usage Pattern

|Use Case|Query Type|
|---|---|
|Find by ID|find|
|Simple filters|JPQL|
|Dynamic search|Criteria|
|Reports|Native SQL|

---

## 🎯 Interview-Ready Summary

> Hibernate provides multiple query mechanisms. The `find` method retrieves entities by primary key using the persistence context. JPQL is an object-oriented query language that operates on entities rather than tables. The Criteria API provides type-safe, dynamic queries, while native queries allow direct SQL execution when advanced database features are required.

---

# 📌 Common & Tricky Interview Questions

### ❓ Is JPQL executed as SQL?

➡️ No. Hibernate converts JPQL into SQL.

---

### ❓ Does `find` always hit the database?

➡️ No. It first checks the first-level cache.

---

### ❓ Difference between JPQL and SQL?

➡️ JPQL works on **entities**, SQL works on **tables**.

---

### ❓ When should you avoid JPQL?

➡️ For heavy reporting or DB-specific queries.

---

### ❓ Is Criteria API faster than JPQL?

➡️ No. It’s for **type safety**, not performance.

---

## 🧭 Next (Still Slow & Logical)

Next natural step:  
👉 **Flush and queries (auto-flush before SELECT)**  
This explains _why a SELECT can trigger an UPDATE_ 😈

Say **“next”** when you’re ready.
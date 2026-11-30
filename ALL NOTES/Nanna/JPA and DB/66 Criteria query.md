---
notion_page_id: 3f5db6aa-17a8-81db-a564-f36a61fdbd0c
---
Nice — **Criteria Query** is where Hibernate/JPA goes from _string-based_ to _compiler-safe_.  
Let’s do this **slow, structured, and practical**, just like we’ve been doing.

We’re talking about **Criteria Query in Java Persistence API**, implemented by **Hibernate**.

---

# 🧩 What is a Criteria Query?

A **Criteria Query** is a **type-safe, programmatic way** to build queries using Java objects **instead of JPQL strings**.

👉 Think of it as **JPQL built using Java code**.

---

## 1️⃣ Why Criteria Query Exists (Real Reason)

### Problem with JPQL

```java
"SELECT u FROM User u WHERE u.name = :name"
```

❌ Field name mistakes → runtime error  
❌ Hard to build dynamic conditions  
❌ No compiler help

---

### Criteria Query Solution

- Uses **Java API**
    
- Compiler checks field names
    
- Perfect for **dynamic queries**
    

---

## 2️⃣ Core Building Blocks (Must Know)

|Component|Purpose|
|---|---|
|EntityManager|Entry point|
|CriteriaBuilder|Creates query parts|
|CriteriaQuery|Represents query|
|Root|Represents entity|
|Predicate|WHERE conditions|

---

## 3️⃣ Basic Criteria Query (SELECT ALL)

```java
CriteriaBuilder cb = entityManager.getCriteriaBuilder();
CriteriaQuery<User> cq = cb.createQuery(User.class);
Root<User> root = cq.from(User.class);

cq.select(root);

List<User> users =
    entityManager.createQuery(cq).getResultList();
```

### What each line means

- `CriteriaBuilder` → factory
    
- `CriteriaQuery<User>` → result type
    
- `Root<User>` → FROM User
    
- `select(root)` → SELECT *
    

---

### Internal Flow (Diagram-safe)

```mermaid
flowchart TD
    A[CriteriaBuilder created]
    B[CriteriaQuery created]
    C[Root entity defined]
    D[Query executed]
    E[Entities returned]

    A --> B
    B --> C
    C --> D
    D --> E
```

---

## 4️⃣ Criteria Query with WHERE Clause

```java
cq.where(
    cb.equal(root.get("name"), "Nanna")
);
```

Full example:

```java
CriteriaBuilder cb = entityManager.getCriteriaBuilder();
CriteriaQuery<User> cq = cb.createQuery(User.class);
Root<User> root = cq.from(User.class);

cq.select(root)
  .where(cb.equal(root.get("name"), "Nanna"));

List<User> users =
    entityManager.createQuery(cq).getResultList();
```

✔ Type-safe  
✔ No JPQL string

---

## 5️⃣ Dynamic Criteria Query (MAIN USE CASE)

This is **why Criteria exists**.

```java
List<Predicate> predicates = new ArrayList<>();

if (name != null) {
    predicates.add(cb.equal(root.get("name"), name));
}

if (status != null) {
    predicates.add(cb.equal(root.get("status"), status));
}

cq.where(predicates.toArray(new Predicate[0]));
```

👉 Conditions added **only if values exist**

This is painful with JPQL but natural with Criteria.

---

## 6️⃣ AND / OR Conditions

### AND (default)

```java
cb.and(
    cb.equal(root.get("status"), "ACTIVE"),
    cb.equal(root.get("role"), "ADMIN")
);
```

### OR

```java
cb.or(
    cb.equal(root.get("role"), "ADMIN"),
    cb.equal(root.get("role"), "USER")
);
```

---

## 7️⃣ Criteria Query with Sorting

```java
cq.orderBy(cb.asc(root.get("name")));
```

Descending:

```java
cq.orderBy(cb.desc(root.get("createdAt")));
```

---

## 8️⃣ Criteria Query with COUNT (Aggregate)

```java
CriteriaQuery<Long> cq = cb.createQuery(Long.class);
Root<User> root = cq.from(User.class);

cq.select(cb.count(root));

Long count =
    entityManager.createQuery(cq).getSingleResult();
```

✔ Fully type-safe  
✔ No casting

---

## 9️⃣ Criteria Query Projection (DTO)

```java
CriteriaQuery<UserDto> cq =
    cb.createQuery(UserDto.class);

Root<User> root = cq.from(User.class);

cq.select(
    cb.construct(
        UserDto.class,
        root.get("name"),
        root.get("email")
    )
);

List<UserDto> result =
    entityManager.createQuery(cq).getResultList();
```

✔ No `Object[]`  
✔ Clean DTO mapping

---

## 🔟 Criteria vs JPQL vs NamedQuery

|Feature|Criteria|JPQL|NamedQuery|
|---|---|---|---|
|Type-safe|✅|❌|❌|
|Dynamic|✅|⚠|❌|
|Readability|❌|✅|✅|
|Startup validation|❌|❌|✅|
|Best use|Dynamic search|Simple queries|Stable queries|

---

## 🧠 Mental Model (Lock This In)

```text
Criteria Query = Java-built JPQL
JPQL           = String-built query
```

---

## 🎯 Interview-Ready Answer

> Criteria Query is a type-safe, programmatic API provided by JPA to build dynamic queries using Java objects instead of JPQL strings. It is mainly used when queries need to be built dynamically at runtime while avoiding runtime errors caused by invalid field names.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why is Criteria Query considered type-safe?

➡️ Because it uses Java types and fields checked at compile time.

---

### ❓ Is Criteria Query faster than JPQL?

➡️ No. It improves safety, not performance.

---

### ❓ Why is Criteria API considered verbose?

➡️ Because it replaces short JPQL strings with multiple Java objects.

---

### ❓ When should Criteria Query be avoided?

➡️ For simple static queries (use JPQL or NamedQuery).

---

### ❓ Can Criteria Query replace JPQL completely?

➡️ No. It complements JPQL.

---

## 🧭 Next Perfect Topic

Now the **natural next step** is:  
👉 **DTO / Projection queries (JPQL vs Criteria)**  
OR  
👉 **N+1 problem & Fetch Join** (VERY important)

Say **“next + topic”** and we continue 🚀
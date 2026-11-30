---
notion_page_id: 3f5db6aa-17a8-815f-bff9-e4c35bfff176
---
Nice, **NamedQuery** is a big one — both **interview-heavy** and **real-project useful**.  
Let’s unpack it slowly, cleanly, and with **execution examples you can reuse**.

We’re talking about **NamedQuery in Java Persistence API**, typically implemented by **Hibernate**.

---

# 🧩 What is a NamedQuery?

A **NamedQuery** is a **JPQL (or HQL) query** that is:

- Defined **once**
    
- Given a **name**
    
- Compiled & validated **at application startup**
    
- Reused by name at runtime
    

👉 Think of it as **“predefined JPQL”**

---

## 1️⃣ Why NamedQuery Exists (The Real Reason)

Before NamedQuery, people wrote JPQL like this everywhere:

```java
entityManager.createQuery(
    "SELECT u FROM User u WHERE u.status = 'ACTIVE'"
);
```

Problems ❌

- Same query copied in many places
    
- Typos discovered **only at runtime**
    
- Hard to refactor
    
- No central visibility
    

NamedQuery fixes this.

---

## 2️⃣ How to Define a NamedQuery (Entity Level)

### Basic Example

```java
@Entity
@NamedQuery(
    name = "User.findActive",
    query = "SELECT u FROM User u WHERE u.status = 'ACTIVE'"
)
public class User {
    @Id
    private Long id;
}
```

### Important rules

- Defined **on entity class**
    
- Uses **entity name + fields**
    
- Query is **JPQL**, not SQL
    

---

## 3️⃣ When Is a NamedQuery Parsed?

🔥 **At application startup**

If this query is wrong:

```java
query = "SELECT x FROM User u" // invalid
```

👉 Your application **will fail to start**

This is a **huge advantage**.

---

## 4️⃣ Executing a NamedQuery (TypedQuery – Recommended)

```java
TypedQuery<User> query =
    entityManager.createNamedQuery(
        "User.findActive",
        User.class
    );

List<User> users = query.getResultList();
```

✔ Type-safe  
✔ No casting  
✔ Clean

---

## 5️⃣ Executing a NamedQuery (Untyped – Allowed but discouraged)

```java
Query query =
    entityManager.createNamedQuery("User.findActive");

List users = query.getResultList();
```

❌ Raw list  
❌ Casting needed

---

## 6️⃣ NamedQuery with Parameters

### Definition

```java
@NamedQuery(
    name = "User.findByEmail",
    query = "SELECT u FROM User u WHERE u.email = :email"
)
```

### Execution

```java
TypedQuery<User> query =
    entityManager.createNamedQuery(
        "User.findByEmail",
        User.class
    );

User user = query
    .setParameter("email", "nanna@mail.com")
    .getSingleResult();
```

---

## 7️⃣ Multiple NamedQueries on Same Entity

```java
@Entity
@NamedQueries({
    @NamedQuery(
        name = "User.findActive",
        query = "SELECT u FROM User u WHERE u.status = 'ACTIVE'"
    ),
    @NamedQuery(
        name = "User.findAll",
        query = "SELECT u FROM User u"
    )
})
public class User {}
```

✔ Clean  
✔ Centralized  
✔ Maintainable

---

## 8️⃣ NamedQuery Execution Flow (Safe Diagram)

```mermaid
flowchart TD
    A[Application startup]
    B[NamedQuery parsed and validated]
    C[Application running]
    D[createNamedQuery called]
    E[Query executed]
    F[Entities returned]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
```

---

## 9️⃣ NamedQuery vs Normal JPQL

|Feature|NamedQuery|Inline JPQL|
|---|---|---|
|Defined once|✅|❌|
|Startup validation|✅|❌|
|Reusability|✅|❌|
|Readability|✅|⚠|
|Flexibility|⚠|✅|

👉 Use **NamedQuery for stable queries**  
👉 Use **inline JPQL for dynamic queries**

---

## 🔟 NamedNativeQuery (Quick Mention)

You can also define **SQL** as a named query:

```java
@NamedNativeQuery(
    name = "User.nativeActive",
    query = "SELECT * FROM users WHERE status = 'ACTIVE'",
    resultClass = User.class
)
```

Used when:

- DB-specific SQL
    
- Reports
    
- Performance tuning
    

---

## 🧠 Mental Model (Lock This In)

```text
NamedQuery = precompiled, reusable JPQL
Inline JPQL = dynamic, flexible JPQL
```

---

## 🎯 Interview-Ready Answer (Perfect)

> A NamedQuery is a statically defined JPQL query associated with an entity and identified by a name. It is parsed and validated at application startup, improving reliability and maintainability. NamedQueries are executed using EntityManager and are commonly used for reusable and stable queries.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why are NamedQueries validated at startup?

➡️ To catch JPQL errors early and fail fast.

---

### ❓ Are NamedQueries faster than normal queries?

➡️ Slightly, because they are pre-parsed.

---

### ❓ Can NamedQuery be dynamic?

➡️ ❌ No. They are static by design.

---

### ❓ Can we use TypedQuery with NamedQuery?

➡️ ✅ Yes (recommended).

---

### ❓ Where should NamedQueries be defined?

➡️ On the entity class or in `orm.xml`.

---

### ❓ Should every query be a NamedQuery?

➡️ ❌ No — only stable, reusable ones.

---

## 🧭 What Should We Do Next?

Perfect next topics (pick one):  
1️⃣ **DTO / Projection queries**  
2️⃣ **N+1 problem & fetch joins**  
3️⃣ **Criteria vs JPQL in real apps**

Say **“next + topic number”** 👍
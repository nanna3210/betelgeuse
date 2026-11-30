---
notion_page_id: 3f5db6aa-17a8-8164-8cb5-ea8e25878e31
---
Perfect 👍  
**Native SQL Query** is the last piece of the Hibernate querying puzzle — and it answers the question:

> “What if JPQL / Criteria is NOT enough?”

Let’s do this **slow, practical, and interview-ready**.

We’re talking about **Native SQL Queries in Java Persistence API**, executed by **Hibernate**.

---

# 🧩 What is a Native SQL Query?

A **Native SQL Query** lets you write **pure database SQL** inside Hibernate/JPA.

👉 You write **exactly what the database understands**  
👉 Hibernate just executes it and optionally maps the result

---

## 1️⃣ Why Do We Need Native SQL?

JPQL / Criteria cannot handle everything:

❌ Database-specific functions  
❌ Complex reporting queries  
❌ Performance-critical joins  
❌ Stored procedures  
❌ Vendor features (CTE, window functions)

👉 Native SQL exists for **power + control**

---

## 2️⃣ Basic Native SQL Query (Raw Result)

```java
Query query =
    entityManager.createNativeQuery(
        "SELECT * FROM users"
    );

List<Object[]> rows = query.getResultList();
```

### What you get

```text
Object[] → each row
Object[0] → id
Object[1] → name
Object[2] → email
```

⚠️ No type safety  
⚠️ Column order matters

---

## 3️⃣ Native SQL → Entity Mapping (MOST COMMON)

Hibernate can map SQL results directly to an entity.

```java
List<User> users =
    entityManager.createNativeQuery(
        "SELECT * FROM users WHERE status = 'ACTIVE'",
        User.class
    ).getResultList();
```

### What happens internally

- SQL runs as-is
    
- Hibernate maps columns → entity fields
    
- Returned entities are **managed**
    

✔ Clean  
✔ Powerful  
✔ Very common in real projects

---

## 4️⃣ Native SQL with Parameters (Safe Way)

```java
List<User> users =
    entityManager.createNativeQuery(
        "SELECT * FROM users WHERE email = :email",
        User.class
    )
    .setParameter("email", "nanna@mail.com")
    .getResultList();
```

✔ Prevents SQL injection  
✔ Cleaner than string concatenation

---

## 5️⃣ Native SQL Single Result

```java
User user =
    (User) entityManager.createNativeQuery(
        "SELECT * FROM users WHERE id = :id",
        User.class
    )
    .setParameter("id", 1L)
    .getSingleResult();
```

⚠️ Throws exception if:

- No row
    
- More than one row
    

---

## 6️⃣ Native SQL with Projection (Partial Columns)

```java
Query query =
    entityManager.createNativeQuery(
        "SELECT name, email FROM users"
    );

List<Object[]> rows = query.getResultList();

for (Object[] row : rows) {
    String name = (String) row[0];
    String email = (String) row[1];
}
```

✔ Useful for reports  
❌ Manual mapping  
❌ No type safety

---

## 7️⃣ Native SQL → DTO Mapping (Advanced, Clean)

Using `@SqlResultSetMapping`

### Step 1: DTO

```java
public class UserDto {
    private String name;
    private String email;

    public UserDto(String name, String email) {
        this.name = name;
        this.email = email;
    }
}
```

### Step 2: Mapping

```java
@SqlResultSetMapping(
    name = "UserDtoMapping",
    classes = @ConstructorResult(
        targetClass = UserDto.class,
        columns = {
            @ColumnResult(name = "name"),
            @ColumnResult(name = "email")
        }
    )
)
```

### Step 3: Query

```java
List<UserDto> result =
    entityManager.createNativeQuery(
        "SELECT name, email FROM users",
        "UserDtoMapping"
    ).getResultList();
```

✔ Clean  
✔ No `Object[]`  
✔ Production-ready

---

## 8️⃣ NamedNativeQuery (Predefined SQL)

```java
@NamedNativeQuery(
    name = "User.findActiveNative",
    query = "SELECT * FROM users WHERE status = 'ACTIVE'",
    resultClass = User.class
)
```

Execution:

```java
List<User> users =
    entityManager
        .createNamedQuery("User.findActiveNative", User.class)
        .getResultList();
```

✔ Startup validation  
✔ Reusable  
✔ Clean architecture

---

## 9️⃣ Native SQL vs JPQL vs Criteria

|Feature|Native SQL|JPQL|Criteria|
|---|---|---|---|
|Uses DB SQL|✅|❌|❌|
|Portable|❌|✅|✅|
|Type-safe|❌|❌|✅|
|Performance control|✅|⚠|⚠|
|Best for|Reports, tuning|Business logic|Dynamic search|

---

## 🧠 Mental Model (Lock This In)

```text
JPQL      → entity-focused, portable
Criteria  → dynamic, type-safe
Native SQL→ raw power, DB-specific
```

---

## 🎯 Interview-Ready Answer

> A native SQL query allows developers to execute raw database SQL within Hibernate or JPA. It is useful for complex queries, database-specific features, performance tuning, and reporting. Hibernate can map native SQL results to entities, DTOs, or raw Object arrays depending on the use case.

---

# 📌 Common & Tricky Interview Questions

### ❓ Are native SQL query results managed by Hibernate?

➡️ Yes, **if mapped to an entity**.

---

### ❓ Does native SQL bypass Hibernate?

➡️ SQL execution bypasses JPQL parsing, but **Hibernate still manages mapping and lifecycle**.

---

### ❓ Is native SQL faster than JPQL?

➡️ Not always — but it gives **more control**.

---

### ❓ When should native SQL be avoided?

➡️ When portability and maintainability matter.

---

### ❓ Can native SQL trigger auto-flush?

➡️ ✅ Yes — flush rules still apply.

---

## 🧭 What’s the Perfect Next Topic?

You now know **ALL query types**.  
The **natural next step** is:

👉 **N+1 problem & Fetch Join** (this is where performance lives and dies)

Say **“next”** and we go there 🚀
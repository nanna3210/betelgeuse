---
notion_page_id: 3f5db6aa-17a8-812d-9fb1-e0095eb45029
---
Perfect topic 👍 — this sits right at the **intersection of JPQL correctness, readability, and runtime bugs**.

I’ll explain **positional parameters**, **named parameters**, and the **annotations involved**, with **exact code**, **what can go wrong**, and **clear rules**.

---

# 🧩 What Are Query Parameters in JPA?

Query parameters let you **bind runtime values** into JPQL / SQL safely.

They solve:

- SQL injection
    
- Reusability
    
- Readability
    
- Type safety (to some extent)
    

There are **TWO kinds** in JPQL:

1. **Positional parameters**
    
2. **Named parameters**
    

---

# 1️⃣ Positional Parameters (`?1`, `?2`, …)

### Definition

> Parameters identified by **position number**, not by name.

---

## 📄 `UserRepository.java` (Positional)

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.status = ?1
     AND u.age > ?2
""")
List<User> findUsers(String status, Integer age);
```

### Binding rules

|JPQL|Method argument|
|---|---|
|`?1`|1st parameter|
|`?2`|2nd parameter|

---

## ⚠️ Common Problems with Positional Parameters

### ❌ Reordering breaks query silently

```java
List<User> findUsers(Integer age, String status); // 💥 wrong binding
```

JPQL still uses:

```text
?1 → age
?2 → status
```

👉 **No compiler error, wrong results**

---

### ❌ Hard to read in complex queries

```sql
WHERE u.name LIKE ?1
  AND u.status = ?2
  AND u.createdAt > ?3
```

Maintenance nightmare.

---

## 📌 Verdict on Positional Parameters

- ✅ Short queries
    
- ❌ Fragile
    
- ❌ Poor readability
    
- ❌ Error-prone in refactors
    

---

# 2️⃣ Named Parameters (`:name`, `:status`)

### Definition

> Parameters identified by **explicit names**.

---

## 📄 `UserRepository.java` (Named)

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.status = :status
     AND u.age > :age
""")
List<User> findUsers(
    @Param("status") String status,
    @Param("age") Integer age
);
```

---

## ✅ Why Named Parameters Are Better

- Order doesn’t matter
    
- Self-documenting
    
- Safer refactoring
    
- Easier to debug
    
- Industry standard
    

---

## Reordering is SAFE

```java
List<User> findUsers(
    @Param("age") Integer age,
    @Param("status") String status
);
```

✔ Works  
✔ Correct binding  
✔ No risk

---

# 3️⃣ The `@Param` Annotation (VERY IMPORTANT)

### What it does

```java
@Param("status")
```

Binds:

```text
method parameter → JPQL named parameter
```

---

## ❌ What Happens If You Forget `@Param`

```java
@Query("""
   SELECT u FROM User u WHERE u.status = :status
""")
List<User> findUsers(String status); // ❌
```

### Runtime error

```text
Named parameter not bound : status
```

📌 **Rule**

> Always use `@Param` with named parameters  
> (unless parameter name discovery is enabled)

---

# 4️⃣ Parameter Name Discovery (Why Sometimes It Works)

If:

- You compile with `-parameters`
    
- Or use Spring Boot defaults
    

Then this _might_ work:

```java
List<User> findUsers(String status);
```

But…

🚨 **DO NOT rely on this**

- Breaks across compilers
    
- Breaks with refactoring
    
- Fails silently
    

📌 **Best practice**

> Always write `@Param`

---

# 5️⃣ Mixing Positional and Named Parameters ❌

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.status = ?1
     AND u.age > :age
""")
```

🚫 **Illegal**

```text
Cannot mix positional and named parameters
```

---

# 6️⃣ Parameters in `LIKE`, `IN`, and Collections

## LIKE

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.name LIKE %:name%
""")
List<User> findByName(@Param("name") String name);
```

---

## IN Clause

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.status IN :statuses
""")
List<User> findByStatuses(
    @Param("statuses") List<String> statuses
);
```

⚠️ Empty list → **invalid SQL** (handle before calling)

---

# 7️⃣ Parameters in Native Queries

## 📄 `UserRepository.java`

```java
@Query(
   value = "SELECT * FROM users WHERE status = :status",
   nativeQuery = true
)
List<User> findUsersNative(@Param("status") String status);
```

✔ Same rules  
✔ Same annotations  
✔ Still safer than string concatenation

---

# 8️⃣ Parameters + `@Modifying` Queries

```java
@Modifying
@Query("""
   UPDATE User u
   SET u.status = :status
   WHERE u.createdAt < :date
""")
int updateStatus(
    @Param("status") String status,
    @Param("date") LocalDate date
);
```

⚠️ Must be called inside `@Transactional`.

---

# 🧠 Summary Table (Interview Gold)

|Feature|Positional|Named|
|---|---|---|
|Readability|❌ Low|✅ High|
|Refactor safe|❌ No|✅ Yes|
|Order dependent|✅ Yes|❌ No|
|Best practice|❌ No|✅ Yes|
|Complex queries|❌ Painful|✅ Clean|

---

# 🎯 Interview-Ready Answer

> JPQL supports positional and named parameters. Positional parameters are order-based and error-prone, while named parameters are safer, more readable, and refactor-friendly. In Spring Data JPA, named parameters combined with `@Param` are the recommended best practice.

---

# 📌 Common & Tricky Interview Questions

### ❓ Can we mix positional and named parameters?

➡️ ❌ No.

### ❓ What happens if a named parameter is missing?

➡️ Runtime exception.

### ❓ Which is preferred in production?

➡️ Named parameters.

### ❓ Do named parameters prevent SQL injection?

➡️ ✅ Yes.

### ❓ Does `@Param` work with native queries?

➡️ ✅ Yes.

---

## 🚀 What’s Next?

Strong follow-ups:

1️⃣ **Handling empty IN-clause parameters safely**  
2️⃣ **Dynamic JPQL without Specifications**  
3️⃣ **JPQL vs Native SQL edge cases**

Say **`next + number`** 🔥
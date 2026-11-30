---
notion_page_id: 3f5db6aa-17a8-8197-bd8a-f6a12ee87cca
---
Excellent topic 👍  
**Null handling in Spring Data JPA repository methods** is _quietly dangerous_ and interviewers love testing this.

I’ll explain **what returns `null`, what throws, what returns `Optional`, why**, and **how to write safe code** — with **real repository + service code**.

No Specifications. Pure **Spring Data JPA + JPQL mindset**.

---

# 🧩 What “Null Handling” Means in Repositories

It answers questions like:

- What happens if **no row exists**?
    
- Do we get `null`, `Optional.empty()`, empty list, or exception?
    
- Who is responsible for handling it — repository or service?
    

---

# 🔥 Rule #1 (Memorize This)

> **Spring Data JPA NEVER returns `null` for collection queries.**  
> **Single-result queries are where problems start.**

---

# 1️⃣ `findById()` — Optional (SAFE)

## 📄 `UserRepository.java`

```java
Optional<User> findById(Long id);
```

### Behavior

|Case|Result|
|---|---|
|Row exists|`Optional<User>`|
|No row|`Optional.empty()`|
|DB error|Exception|

✔ Best design  
✔ Forces caller to think about absence

---

## 📄 `UserService.java`

```java
public User getUser(Long id) {
    return userRepository.findById(id)
        .orElseThrow(() -> new RuntimeException("User not found"));
}
```

✅ **Recommended approach**

---

# 2️⃣ `findByEmail()` — Can Return `null` (DANGEROUS)

## 📄 `UserRepository.java`

```java
User findByEmail(String email);
```

### Behavior

|Case|Result|
|---|---|
|Row exists|`User`|
|No row|`null` ❌|
|Multiple rows|Exception|

🚨 **This is the #1 source of `NullPointerException`**

---

## ❌ BAD Service Code

```java
User user = userRepository.findByEmail(email);
user.getStatus(); // 💥 NullPointerException
```

---

## ✅ FIX 1: Use `Optional`

```java
Optional<User> findByEmail(String email);
```

```java
userRepository.findByEmail(email)
    .ifPresent(user -> System.out.println(user.getStatus()));
```

✔ Safe  
✔ Explicit

---

# 3️⃣ Collection Queries — NEVER Return `null`

## 📄 `UserRepository.java`

```java
List<User> findByStatus(String status);
```

### Behavior

|Case|Result|
|---|---|
|Rows exist|`List<User>`|
|No rows|`empty list` ✅|
|DB error|Exception|

📌 **You never need null-check for collections**

---

## ✅ Correct Usage

```java
List<User> users = userRepository.findByStatus("ACTIVE");

if (users.isEmpty()) {
    // no matching users
}
```

❌ Never do:

```java
if (users == null) { ... } // pointless
```

---

# 4️⃣ `@Query + getSingleResult()` — EXCEPTION ZONE

## 📄 `UserRepository.java`

```java
@Query("""
   SELECT u FROM User u WHERE u.email = :email
""")
User findUserByEmail(@Param("email") String email);
```

### What happens internally

Spring uses `getSingleResult()`.

|Case|Result|
|---|---|
|1 row|User|
|0 rows|`NoResultException` ❌|
|>1 row|`NonUniqueResultException` ❌|

---

## ✅ FIX: Return `Optional`

```java
@Query("""
   SELECT u FROM User u WHERE u.email = :email
""")
Optional<User> findUserByEmail(@Param("email") String email);
```

✔ Converts exceptions into `Optional.empty()`

---

# 5️⃣ COUNT / EXISTS Queries — NEVER `null`

## 📄 `UserRepository.java`

```java
long countByStatus(String status);
boolean existsByEmail(String email);
```

### Behavior

|Method|No rows|
|---|---|
|`countBy...`|`0`|
|`existsBy...`|`false`|

✔ Null-safe by design  
✔ Preferred for checks

---

# 6️⃣ Bulk UPDATE / DELETE — Return Row Count

## 📄 `UserRepository.java`

```java
@Modifying
@Query("""
   UPDATE User u
   SET u.status = 'INACTIVE'
   WHERE u.createdAt < :date
""")
int deactivateOldUsers(LocalDate date);
```

### Behavior

|Case|Result|
|---|---|
|Rows updated|`>0`|
|No rows|`0`|
|Failure|Exception|

❌ Never returns `null`

---

# 7️⃣ JPQL Projection Queries (DTO / Object[])

## 📄 `UserRepository.java`

```java
@Query("""
   SELECT u.name, u.email
   FROM User u
   WHERE u.status = :status
""")
List<Object[]> findUserData(String status);
```

### Behavior

|Case|Result|
|---|---|
|Rows exist|`List<Object[]>`|
|No rows|`empty list`|
|Row fields null|`null` inside array|

⚠ **Row exists ≠ fields non-null**

---

# 🧠 Summary Table (INTERVIEW GOLD)

|Repository Method Type|No Data Result|
|---|---|
|`findById`|`Optional.empty()`|
|`findByX()` (entity)|`null` ❌|
|`findByX()` (Optional)|`Optional.empty()`|
|`findAll / findByStatus`|Empty List|
|`countByX`|`0`|
|`existsByX`|`false`|
|Bulk update/delete|`0`|
|`@Query single result`|Exception (unless Optional)|

---

# 🎯 Interview-Ready Answer (Perfect)

> Spring Data JPA handles nulls differently based on return type. Collection queries always return empty lists, never null. Single-entity queries may return null or throw exceptions unless Optional is used. Using Optional in repository methods is the recommended way to handle absent data safely and explicitly.

---

# 📌 Common & Tricky Interview Questions

### ❓ Should repositories return Optional or null?

➡️ **Optional (recommended)**

### ❓ Can a repository return null List?

➡️ ❌ Never.

### ❓ Does `findById()` ever return null?

➡️ ❌ Always Optional.

### ❓ How to avoid `NoResultException`?

➡️ Use `Optional` return type.

### ❓ Who should handle null — repository or service?

➡️ Repository exposes Optional, service decides behavior.

---

## 🚀 What’s Next?

Strong follow-ups from here:

1️⃣ **Exception translation in Spring Data JPA**  
2️⃣ **`@Transactional(readOnly = true)` and performance**  
3️⃣ **Difference between `Optional.orElse` vs `orElseGet` (DB impact)**

Say **`next + number`** 🔥
Great, this is a **modern Java + Spring** topic and it directly connects to the **null-handling problems** we just discussed.

I’ll explain **what `@NullMarked` and `@Nullable` are**, **why they exist**, **how they change behavior**, and **how to use them correctly in Spring Data JPA code**.

---

# 🧩 Why `@NullMarked` and `@Nullable` Exist

Java’s biggest weakness:

> **The type system does not express nullability**

So tools (IDE, compiler plugins, static analyzers) **cannot warn you** about possible `NullPointerException`s.

`@NullMarked` and `@Nullable` fix that by making **nullability explicit**.

---

# 🔥 Core Idea (One Line)

> **`@NullMarked` = everything is NON-null by default**  
> **`@Nullable` = explicit opt-in for null**

This flips Java’s unsafe default.

---

# 1️⃣ `@NullMarked` — “Non-null by default”

### Where it comes from

```java
import org.jspecify.annotations.NullMarked;
```

### What it means

If a class or package is annotated with `@NullMarked`:

- Parameters → **non-null**
    
- Return values → **non-null**
    
- Fields → **non-null**
    
- Unless explicitly annotated with `@Nullable`
    

---

## Example: Repository with `@NullMarked`

### 📄 `UserRepository.java`

```java
@NullMarked
public interface UserRepository extends JpaRepository<User, Long> {

    User findByEmail(String email); // ❌ static analysis warning
}
```

### Why this is a problem

We KNOW:

- `findByEmail()` **can return null**
    
- But signature says: **never null**
    

Static analysis tools will now flag this as **incorrect API design**.

---

## ✅ Correct Version

```java
@NullMarked
public interface UserRepository extends JpaRepository<User, Long> {

    @Nullable
    User findByEmail(String email);
}
```

or (better):

```java
Optional<User> findByEmail(String email);
```

---

# 2️⃣ `@Nullable` — “This CAN be null”

### Import

```java
import org.jspecify.annotations.Nullable;
```

### What it does

It explicitly tells:

- IDE
    
- Compiler plugins
    
- Code reviewers
    

👉 **Null is allowed here**

---

## Example: Service Method

### 📄 `UserService.java`

```java
@NullMarked
@Service
public class UserService {

    public String getUserStatus(@Nullable User user) {
        if (user == null) {
            return "UNKNOWN";
        }
        return user.getStatus();
    }
}
```

Without `@Nullable`:

- Static analysis would warn
    
- Code contradicts contract
    

---

# 3️⃣ Package-Level `@NullMarked` (BEST PRACTICE)

Instead of annotating every class:

### 📄 `package-info.java`

```java
@NullMarked
package com.example.demo;

import org.jspecify.annotations.NullMarked;
```

### Result

- Entire package is **non-null by default**
    
- You only annotate **exceptions**
    

This is how **large Spring projects** do it.

---

# 4️⃣ Spring Data JPA + Nullability (REAL IMPACT)

### ❌ BAD Repository (lying API)

```java
User findByEmail(String email);
```

Caller code:

```java
user.getStatus(); // 💥 NPE possible
```

---

### ✅ GOOD Repository (explicit)

```java
@Nullable
User findByEmail(String email);
```

or best:

```java
Optional<User> findByEmail(String email);
```

---

# 5️⃣ `@Nullable` vs `Optional` (Important Difference)

|Aspect|`@Nullable`|`Optional`|
|---|---|---|
|Expresses absence|Yes|Yes|
|Forces handling|❌ No|✅ Yes|
|Runtime object|❌ No|✅ Yes|
|Best for|Fields, params|Return values|

### Rule of thumb

- **Return values → `Optional`**
    
- **Parameters / fields → `@Nullable`**
    

---

# 6️⃣ Example: Combining All (Clean, Modern Code)

### 📄 `UserRepository.java`

```java
@NullMarked
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmail(String email);

    List<User> findByStatus(String status); // never null
}
```

---

### 📄 `UserService.java`

```java
@NullMarked
@Service
public class UserService {

    public String getStatus(Optional<User> userOpt) {
        return userOpt
            .map(User::getStatus)
            .orElse("UNKNOWN");
    }
}
```

✔ No NPE  
✔ Self-documenting  
✔ IDE warnings catch bugs early

---

# 🧠 Why This Matters in Real Projects

- Prevents **hidden null bugs**
    
- Makes APIs **honest**
    
- Improves **IDE autocomplete & warnings**
    
- Critical in **large codebases**
    
- Increasingly asked in **senior interviews**
    

---

# 🎯 Interview-Ready Answer

> `@NullMarked` makes all types non-null by default, forcing developers to explicitly mark nullable values using `@Nullable`. This improves API correctness and enables static analysis tools to detect potential null pointer issues. In Spring Data JPA, it helps correctly model repository methods that may return no data.

---

# 📌 Common & Tricky Interview Questions

### ❓ Is `@NullMarked` a runtime feature?

➡️ ❌ No — compile-time / static analysis only.

### ❓ Does Spring enforce `@Nullable`?

➡️ ❌ No — it’s for tools, not runtime behavior.

### ❓ Should repositories return `@Nullable` or `Optional`?

➡️ **Optional (preferred)**

### ❓ Can `@NullMarked` replace `Optional`?

➡️ ❌ No — they solve different problems.

### ❓ Is this Java standard?

➡️ Part of **JSR / jspecify**, not core Java (yet).

---

## 🚀 What’s Next?

Great follow-ups from here:

1️⃣ **Exception translation in Spring (`@Repository`)**  
2️⃣ **`Optional` pitfalls (orElse vs orElseGet)**  
3️⃣ **Null-safety in DTO projections**

Say **`next + number`** and we’ll continue 🔥
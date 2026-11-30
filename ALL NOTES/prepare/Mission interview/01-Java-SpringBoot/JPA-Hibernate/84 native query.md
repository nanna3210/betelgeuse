---
notion_page_id: 3f5db6aa-17a8-81e9-81d3-c1e68c653470
---
Perfect — let’s do **Native Queries in Spring Data JPA** the _right_ way: **what they are, when to use them, how to write them safely, how results are mapped, and what can go wrong**.

No specs. Pure **JPQL vs Native SQL**, production-focused.

---

# 🧩 What Is a Native Query?

> A **native query** is a SQL query written in the **database’s native SQL dialect**, executed by JPA **without JPQL translation**.

Spring Data JPA just passes it straight to the database.

---

# 🔥 When Do You NEED Native Queries?

Use native queries **only when JPQL is insufficient**, such as:

- Database-specific features (JSON, ARRAY, window functions)
    
- Complex reporting queries
    
- Performance-critical SQL
    
- Legacy SQL
    
- Stored procedures
    

📌 **Rule of thumb**

> JPQL first → Native SQL only if JPQL can’t express it cleanly.

---

# 1️⃣ Basic Native Query (Entity Mapping)

## 📄 `UserRepository.java`

```java
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    @Query(
        value = "SELECT * FROM users WHERE status = :status",
        nativeQuery = true
    )
    List<User> findByStatusNative(@Param("status") String status);
}
```

### How this works

- SQL executes directly
    
- Column names must match entity mappings
    
- Result is mapped to `User`
    

---

## ⚠️ Common Failure

```sql
SELECT id, name FROM users
```

💥 Fails because:

- Entity expects **all mapped columns**
    
- Missing columns → mapping error
    

---

# 2️⃣ Native Query with Selected Columns (Object[])

## 📄 `UserRepository.java`

```java
@Query(
    value = "SELECT name, email FROM users WHERE status = :status",
    nativeQuery = true
)
List<Object[]> findUserDataNative(@Param("status") String status);
```

## Usage

```java
for (Object[] row : result) {
    String name = (String) row[0];
    String email = (String) row[1];
}
```

⚠️ Order matters  
⚠️ No type safety

---

# 3️⃣ Native Query → Interface Projection (BEST PRACTICE)

## 📄 `UserSummary.java`

```java
public interface UserSummary {
    String getName();
    String getEmail();
}
```

## 📄 `UserRepository.java`

```java
@Query(
    value = "SELECT name, email FROM users WHERE status = :status",
    nativeQuery = true
)
List<UserSummary> findUserSummaries(@Param("status") String status);
```

### Why this is great

- No `Object[]`
    
- Cleaner code
    
- Spring maps columns by alias → getter name
    

📌 Column alias **must match** getter name.

---

# 4️⃣ Native Query with Pagination (IMPORTANT)

## 📄 `UserRepository.java`

```java
@Query(
    value = "SELECT * FROM users WHERE status = :status",
    countQuery = "SELECT COUNT(*) FROM users WHERE status = :status",
    nativeQuery = true
)
Page<User> findByStatusNativePaged(
    @Param("status") String status,
    Pageable pageable
);
```

⚠️ Without `countQuery` → pagination breaks.

---

# 5️⃣ Native Query + IN Clause

```java
@Query(
    value = "SELECT * FROM users WHERE status IN (:statuses)",
    nativeQuery = true
)
List<User> findByStatuses(
    @Param("statuses") List<String> statuses
);
```

🚨 **Empty list breaks SQL**

```text
IN ()
```

📌 Handle emptiness in service layer.

---

# 6️⃣ Native Query + @Modifying (UPDATE / DELETE)

## 📄 `UserRepository.java`

```java
@Modifying
@Query(
    value = "UPDATE users SET status = :status WHERE created_at < :date",
    nativeQuery = true
)
int deactivateUsers(
    @Param("status") String status,
    @Param("date") LocalDate date
);
```

## 📄 `UserService.java`

```java
@Transactional
public void deactivateOldUsers() {
    userRepository.deactivateUsers(
        "INACTIVE",
        LocalDate.now().minusYears(1)
    );
}
```

⚠️ Must be inside `@Transactional`.

---

# 7️⃣ Native Query + JOIN

```java
@Query(
    value = """
        SELECT u.*
        FROM users u
        JOIN roles r ON u.role_id = r.id
        WHERE r.role_name = :role
    """,
    nativeQuery = true
)
List<User> findUsersByRole(@Param("role") String role);
```

✔ Full SQL control  
✔ Database-specific optimizations

---

# 8️⃣ Native Query + Database Functions

Example: PostgreSQL JSON

```java
@Query(
    value = """
        SELECT *
        FROM users
        WHERE metadata->>'country' = :country
    """,
    nativeQuery = true
)
List<User> findByCountry(@Param("country") String country);
```

🔥 Impossible in JPQL  
🔥 Perfect native query use case

---

# 🧠 Native Query vs JPQL (Clear Comparison)

|Feature|JPQL|Native SQL|
|---|---|---|
|Database independent|✅|❌|
|Entity aware|✅|❌|
|Compile-time safety|⚠️|❌|
|DB-specific features|❌|✅|
|Pagination support|✅|⚠️ manual|
|Maintenance|Easy|Hard|

---

# 🎯 Interview-Ready Answer

> Native queries allow executing database-specific SQL directly through Spring Data JPA. They are useful for performance-critical queries, legacy SQL, or features not supported by JPQL, but they sacrifice portability, type safety, and automatic mapping.

---

# 📌 Common & Tricky Interview Questions

### ❓ Can native queries return entities?

➡️ ✅ Yes, if all mapped columns are selected.

### ❓ Is `@Param` required in native queries?

➡️ ✅ Yes (best practice).

### ❓ Do native queries prevent SQL injection?

➡️ ✅ Yes, when using parameters.

### ❓ Why is `countQuery` needed for pagination?

➡️ Spring can’t derive it from native SQL.

### ❓ Should native queries be your default?

➡️ ❌ No — JPQL first.

---

## 🚀 What’s Next?

Strong follow-ups:

1️⃣ **Stored procedures in Spring Data JPA**  
2️⃣ **Handling empty IN-clause safely**  
3️⃣ **JPQL vs Native SQL performance trade-offs**

Say **`next + number`** 🔥
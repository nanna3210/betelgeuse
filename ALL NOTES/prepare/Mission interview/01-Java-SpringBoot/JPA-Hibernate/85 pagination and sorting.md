---
notion_page_id: 3f5db6aa-17a8-8199-9d03-dc2847944f29
---
Perfect 🔥  
Pagination and Sorting in **Spring Data JPA** is one of the most important production topics.

I’ll explain:

- What is `Pageable`
    
- `Page` vs `Slice` vs `List`
    
- How sorting works
    
- JPQL + native pagination
    
- Common mistakes
    
- Performance realities
    

No specs. Pure JPA.

---

# 🧩 1️⃣ Why Pagination Is Necessary

Without pagination:

```java
List<User> users = userRepository.findAll();
```

💥 Loads ALL rows into memory  
💥 Slow  
💥 Risk of OOM  
💥 Bad API design

---

# 🧠 Core Interfaces

Spring provides:

```text
Pageable   → request object
Page<T>    → full result + metadata
Slice<T>   → partial result (no count)
Sort       → sorting rules
```

---

# 2️⃣ Basic Pagination

## 📄 `UserRepository.java`

```java
Page<User> findByStatus(String status, Pageable pageable);
```

No `@Query` needed.

---

## 📄 `UserService.java`

```java
public Page<User> getActiveUsers() {

    Pageable pageable =
        PageRequest.of(0, 10); // page 0, size 10

    return userRepository.findByStatus("ACTIVE", pageable);
}
```

---

## 🔍 Generated SQL (Conceptually)

```sql
SELECT *
FROM users
WHERE status = 'ACTIVE'
LIMIT 10 OFFSET 0;
```

---

# 3️⃣ Understanding PageRequest

```java
PageRequest.of(pageNumber, pageSize);
```

### Example

```java
PageRequest.of(2, 5);
```

Means:

- Page index = 2 (zero-based)
    
- Size = 5
    
- OFFSET = 2 × 5 = 10
    

---

# 4️⃣ What `Page<T>` Contains

```java
Page<User> page = ...
```

You get:

```text
page.getContent()        → List<User>
page.getTotalElements()  → total rows count
page.getTotalPages()
page.getNumber()         → current page
page.getSize()
page.hasNext()
```

---

# ⚠️ Important: Page Executes TWO Queries

When you use `Page<T>`:

1️⃣ Main query (LIMIT + OFFSET)  
2️⃣ Count query

```sql
SELECT COUNT(*) ...
```

This is important for performance.

---

# 5️⃣ Slice (Better for Performance)

## 📄 `UserRepository.java`

```java
Slice<User> findByStatus(String status, Pageable pageable);
```

Difference:

|Page|Slice|
|---|---|
|Executes count query|❌|
|Has total pages|❌|
|Faster|✅|

Use Slice when:

- You just need "Next page exists?"
    

---

# 6️⃣ Sorting

## Simple Sorting

```java
Sort sort = Sort.by("name").ascending();
```

## Combined with Pagination

```java
PageRequest.of(0, 10, Sort.by("name").descending());
```

---

## Multiple Sort Fields

```java
Sort sort = Sort.by(
    Sort.Order.asc("status"),
    Sort.Order.desc("createdAt")
);
```

---

# 7️⃣ Sorting Without Pagination

```java
List<User> users =
    userRepository.findAll(
        Sort.by("name").ascending()
    );
```

---

# 8️⃣ Pagination + JPQL

## 📄 `UserRepository.java`

```java
@Query("""
   SELECT u
   FROM User u
   WHERE u.age > :age
""")
Page<User> findOlderUsers(
    @Param("age") Integer age,
    Pageable pageable
);
```

✔ Spring automatically applies LIMIT / OFFSET  
✔ Automatically generates count query

---

# 9️⃣ Pagination + Native Query (Important)

## 📄 `UserRepository.java`

```java
@Query(
    value = "SELECT * FROM users WHERE status = :status",
    countQuery = "SELECT COUNT(*) FROM users WHERE status = :status",
    nativeQuery = true
)
Page<User> findUsersNative(
    @Param("status") String status,
    Pageable pageable
);
```

🚨 Without `countQuery`, pagination breaks.

---

# 🔟 Common Mistake: Pagination + Fetch Join

```java
@Query("""
   SELECT u
   FROM User u
   JOIN FETCH u.role
""")
Page<User> findUsers(Pageable pageable); // ❌
```

💥 Exception  
💥 Duplicate results  
💥 Broken count

📌 **Never combine fetch join with Page**

Use:

- `@EntityGraph`
    
- Or two-step query
    

---

# 1️⃣1️⃣ Controller Example (REST)

```java
@GetMapping("/users")
public Page<User> getUsers(
        @RequestParam int page,
        @RequestParam int size) {

    return userRepository.findAll(
        PageRequest.of(page, size)
    );
}
```

---

# 1️⃣2️⃣ Performance Considerations

### OFFSET Problem

Large offset:

```java
PageRequest.of(100000, 10);
```

Generates:

```sql
LIMIT 10 OFFSET 100000
```

💥 Database scans huge rows  
💥 Slow

### Solution

- Use keyset pagination
    
- Or use cursor-based approach
    

---

# 🧠 Mental Model

```text
Pageable = instruction
Page     = data + metadata
Slice    = data + hasNext
Sort     = ORDER BY
```

---

# 🎯 Interview-Ready Answer

> Spring Data JPA provides pagination through the Pageable interface and Page or Slice return types. Page executes an additional count query to provide metadata, while Slice avoids the count query for better performance. Sorting is handled using the Sort class and can be combined with pagination seamlessly.

---

# 📌 Common & Tricky Interview Questions

### ❓ Does Page execute one query or two?

➡️ Two (main + count)

### ❓ When should you use Slice?

➡️ When total count is not needed

### ❓ Can fetch join be used with Page?

➡️ ❌ No

### ❓ Is Pageable zero-based?

➡️ ✅ Yes

### ❓ Does sorting work with native query?

➡️ Yes, but careful with countQuery

---

# 🚀 What’s Next?

Strong advanced topics from here:

1️⃣ **Keyset (cursor) pagination**  
2️⃣ **Pagination performance tuning**  
3️⃣ **Dynamic sorting from API request**

Say `next 1` 🔥
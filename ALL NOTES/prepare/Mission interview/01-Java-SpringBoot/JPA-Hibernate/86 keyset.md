---
notion_page_id: 3f5db6aa-17a8-813d-9ff3-e4f925bcf7de
---
Perfect 🔥  
**Next 1 = Keyset Pagination (Cursor-based Pagination)**  
This is how you build **high-performance pagination for large datasets** in real production systems.

---

# 🚨 Why Offset Pagination Is a Problem

Traditional pagination:

```java
PageRequest.of(100000, 10);
```

Generates SQL:

```sql
SELECT *
FROM users
ORDER BY id
LIMIT 10 OFFSET 100000;
```

### Problem:

Database must:

1. Scan 100,000 rows
    
2. Discard them
    
3. Return 10 rows
    

💥 Slow  
💥 Expensive  
💥 Scales badly

---

# 🧠 What Is Keyset Pagination?

> Instead of OFFSET, we use the last seen value as a cursor.

Instead of:

```text
Give me page 100
```

We say:

```text
Give me next 10 rows after ID = 1050
```

---

# 🔥 Keyset Pagination Query (JPQL)

## 📄 `UserRepository.java`

```java
@Query("""
    SELECT u
    FROM User u
    WHERE u.id > :lastId
    ORDER BY u.id ASC
""")
List<User> findNextUsers(
    @Param("lastId") Long lastId,
    Pageable pageable
);
```

---

## 📄 `UserService.java`

```java
public List<User> getNextUsers(Long lastId) {

    Pageable limit =
        PageRequest.of(0, 10); // no offset

    return userRepository.findNextUsers(lastId, limit);
}
```

---

# 🔍 Generated SQL (Conceptually)

```sql
SELECT *
FROM users
WHERE id > 1050
ORDER BY id ASC
LIMIT 10;
```

✔ No OFFSET  
✔ Uses index  
✔ Very fast

---

# 📊 Offset vs Keyset Comparison

|Feature|Offset|Keyset|
|---|---|---|
|Uses OFFSET|✅|❌|
|Performance on large data|❌ Poor|✅ Excellent|
|Jump to page 10|✅|❌|
|Infinite scroll|❌|✅|
|Stable ordering required|❌|✅|

---

# ⚠️ Important Rule

Keyset requires:

```text
Stable, indexed, ordered column
```

Usually:

- `id`
    
- `createdAt`
    
- Timestamp
    

---

# 🔥 Keyset with Non-ID Field (Example)

## Sort by createdAt

```java
@Query("""
    SELECT u
    FROM User u
    WHERE u.createdAt > :lastCreatedAt
    ORDER BY u.createdAt ASC
""")
List<User> findNextByCreatedAt(
    @Param("lastCreatedAt") LocalDateTime lastCreatedAt,
    Pageable pageable
);
```

---

# 🧠 How Frontend Uses It

Frontend stores:

```json
{
  "lastId": 1050
}
```

Next request:

```
GET /users?after=1050
```

Backend returns:

- Next 10 users
    
- New lastId
    

Perfect for:

- Infinite scroll
    
- Feeds
    
- Large datasets
    

---

# ⚠️ Composite Keyset (Advanced Case)

If sorting by two fields:

```java
ORDER BY createdAt ASC, id ASC
```

Then query becomes:

```sql
WHERE (createdAt > :lastCreatedAt)
   OR (createdAt = :lastCreatedAt AND id > :lastId)
```

This ensures:

- No duplicates
    
- No skipped rows
    

---

# 🧠 Mental Model

```text
Offset pagination
= skip N rows

Keyset pagination
= start after last known key
```

---

# 🎯 Interview-Ready Answer

> Keyset pagination avoids the performance problems of offset pagination by using a cursor-based approach. Instead of skipping rows using OFFSET, it fetches the next set of records based on the last seen value of a sorted column, typically an indexed field like ID or timestamp. This approach scales much better for large datasets.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why is OFFSET slow?

➡️ Because the database must scan and discard rows.

### ❓ Can keyset pagination jump to page 50?

➡️ ❌ No — it’s sequential.

### ❓ When should you use keyset?

➡️ Infinite scroll, feeds, very large tables.

### ❓ Does keyset require sorting?

➡️ ✅ Yes, deterministic ordering.

### ❓ Can keyset replace Page?

➡️ For large data → yes. For UI page numbers → no.

---

# 🚀 Next Advanced Topics

Now you're in **advanced performance tuning** territory.

Choose next:

1️⃣ **Database indexing strategy for JPA queries**  
2️⃣ **Optimistic locking (`@Version`) deep dive**  
3️⃣ **Transaction isolation levels (dirty reads, phantom reads)**

Say `next 1`, `next 2`, or `next 3` 🔥
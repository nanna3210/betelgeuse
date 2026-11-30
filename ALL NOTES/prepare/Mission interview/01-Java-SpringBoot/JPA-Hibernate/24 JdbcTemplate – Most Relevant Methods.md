---
notion_page_id: 3f5db6aa-17a8-8114-9885-f26167325d63
---
Yesss Nanna 😎 this is a **core interview + real project** topic.  
Let’s cover the **most important JdbcTemplate methods**, when to use them, and how they connect to mapping.

We’re talking about **Spring Framework JdbcTemplate** here.

---

# 🧩 JdbcTemplate – Most Relevant Methods

## 🔹 1️⃣ `query()` — For Multiple Rows

Used when your query returns **many rows**.

```java
List<User> users = jdbcTemplate.query(
    "SELECT * FROM users",
    new UserRowMapper()
);
```

### ✔ Used for

- Fetching lists
    
- Custom object mapping
    
- Most common read method
    

---

### 🔄 Flow

```mermaid
flowchart TD
    A[Call query method] --> B[JdbcTemplate executes SQL]
    B --> C[Database returns ResultSet]
    C --> D[Iterate each row]
    D --> E[RowMapper maps row to object]
    E --> F[Return List of objects]

```

---

## 🔹 2️⃣ `queryForObject()` — Exactly One Row

Used when **only ONE record** should exist.

```java
User user = jdbcTemplate.queryForObject(
    "SELECT * FROM users WHERE id = ?",
    new UserRowMapper(),
    1
);
```

### ✔ Used for

- Primary key lookup
    
- Unique constraints
    

⚠ Throws exception if 0 or more than 1 row

---

## 🔹 3️⃣ `queryForList()` — Multiple Rows as Map

Returns **List<Map<String,Object>>**

```java
List<Map<String, Object>> data =
    jdbcTemplate.queryForList("SELECT * FROM users");
```

### ✔ Used for

- Quick queries
    
- Dynamic columns
    
- Debugging
    

❌ Not type-safe

---

## 🔹 4️⃣ `queryForMap()` — Single Row as Map

```java
Map<String, Object> user =
    jdbcTemplate.queryForMap("SELECT * FROM users WHERE id = ?", 1);
```

✔ One row → Map  
❌ Fails if multiple rows

---

## 🔹 5️⃣ `queryForObject()` (Single Column)

```java
Integer count = jdbcTemplate.queryForObject(
    "SELECT COUNT(*) FROM users",
    Integer.class
);
```

✔ Used for aggregates like COUNT, SUM, MAX  
✔ No RowMapper needed

---

## 🔹 6️⃣ `update()` — INSERT / UPDATE / DELETE

```java
int rows = jdbcTemplate.update(
    "UPDATE users SET email=? WHERE id=?",
    "new@mail.com", 1
);
```

### ✔ Returns

Number of rows affected

---

### 🔄 Flow

```mermaid
flowchart TD
    A[Call update method] --> B[JdbcTemplate executes DML SQL]
    B --> C[Database modifies rows]
    C --> D[Return affected row count]

```

---

## 🔹 7️⃣ `batchUpdate()` — Bulk Operations

```java
jdbcTemplate.batchUpdate(
    "INSERT INTO users(name,email) VALUES (?,?)",
    users,
    users.size(),
    (ps, user) -> {
        ps.setString(1, user.getName());
        ps.setString(2, user.getEmail());
    }
);
```

### ✔ Used for

- Bulk inserts
    
- Performance optimization
    

🚀 Much faster than looped inserts

---

## 🔹 8️⃣ `execute()` — For Custom JDBC Logic

```java
jdbcTemplate.execute(connection -> {
    CallableStatement cs = connection.prepareCall("{call my_proc()}");
    return cs.execute();
});
```

✔ Used for:

- Stored procedures
    
- Custom JDBC work
    

---

## 🔹 9️⃣ `query()` with ResultSetExtractor

Instead of RowMapper per row, you handle the **whole ResultSet**.

```java
List<User> users = jdbcTemplate.query("SELECT * FROM users", rs -> {
    List<User> list = new ArrayList<>();
    while (rs.next()) {
        list.add(new User(rs.getLong("id"), rs.getString("name")));
    }
    return list;
});
```

✔ Used when:

- Complex grouping
    
- Parent-child mapping
    

---

# 🧠 When to Use What?

|Scenario|Method|
|---|---|
|Get multiple rows|`query()`|
|Get exactly one row|`queryForObject()`|
|Get scalar value|`queryForObject(sql, Type.class)`|
|Insert/Update/Delete|`update()`|
|Bulk insert/update|`batchUpdate()`|
|Single row as Map|`queryForMap()`|
|Multiple rows as Map|`queryForList()`|
|Complex mapping|`query()` + ResultSetExtractor|
|Stored procedure|`execute()`|

---

# 🧑‍💼 Real Project Example

### Payment System

|Requirement|Method Used|
|---|---|
|Fetch all payments|`query()`|
|Get payment by ID|`queryForObject()`|
|Count failed payments|`queryForObject()` scalar|
|Insert new payment|`update()`|
|Bulk payment import|`batchUpdate()`|

---

# 🎯 Interview-Ready Summary

> JdbcTemplate provides several methods for interacting with the database. `query()` is used for multi-row queries, `queryForObject()` for a single expected row, and `update()` for DML operations. For bulk operations, `batchUpdate()` improves performance. When flexible or dynamic structures are needed, `queryForList()` and `queryForMap()` return results as maps. For advanced cases like stored procedures or complex result processing, `execute()` and ResultSetExtractor are used.

---

# 📌 Common & Tricky Interview Questions

### ❓ Difference between `query()` and `queryForList()`?

`query()` maps to objects via RowMapper.  
`queryForList()` returns raw Map data.

---

### ❓ Why is `batchUpdate()` faster?

Because it reduces database round trips.

---

### ❓ When to use ResultSetExtractor instead of RowMapper?

When you need to process the entire ResultSet (like parent-child relationships).

---

### ❓ Can JdbcTemplate handle transactions?

Yes — when used inside Spring’s `@Transactional`.

---

### ❓ Which method is best for COUNT(*)?

`queryForObject(sql, Integer.class)`

---

If you want, next we can go **NamedParameterJdbcTemplate** (super important for real apps) or **Batch processing deep dive** 🚀
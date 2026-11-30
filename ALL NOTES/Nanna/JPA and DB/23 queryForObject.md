---
notion_page_id: 3f5db6aa-17a8-81c7-b728-c6e3cf105383
---
You’re absolutely right 😄 — we can’t be skipping diagrams now. Let’s fix that properly.

---

# 🧩 `queryForObject()` in Spring Framework JdbcTemplate

## 🧠 What is `queryForObject()`?

`queryForObject()` is used when your SQL query should return **exactly ONE row**.

It maps that single result into:

- A **simple value** (Integer, String, etc.) OR
    
- A **custom object** (using RowMapper)
    

---

## 🔄 How `queryForObject()` Works Internally

```mermaid
flowchart TD
    A[Call queryForObject()] --> B[JdbcTemplate executes SQL]
    B --> C[Database returns ResultSet]
    C --> D{How many rows?}
    D -->|0 rows| E[Throw EmptyResultDataAccessException]
    D -->|More than 1| F[Throw IncorrectResultSizeDataAccessException]
    D -->|Exactly 1| G[Map row using RowMapper or required type]
    G --> H[Return mapped object]
```

---

## 📌 Method Variants

### 1️⃣ Single Column → Simple Type

```java
Integer count = jdbcTemplate.queryForObject(
    "SELECT COUNT(*) FROM users",
    Integer.class
);
```

✔ No RowMapper  
✔ Used for aggregate values

---

### 2️⃣ Single Row → Custom Object

```java
User user = jdbcTemplate.queryForObject(
    "SELECT * FROM users WHERE id = ?",
    new UserRowMapper(),
    1
);
```

---

### 3️⃣ Lambda Mapping

```java
User user = jdbcTemplate.queryForObject(
    "SELECT * FROM users WHERE id = ?",
    (rs, rowNum) -> new User(
        rs.getLong("id"),
        rs.getString("name"),
        rs.getString("email")
    ),
    1
);
```

---

## ⚠️ Important Exceptions

|Situation|Exception|
|---|---|
|No rows found|`EmptyResultDataAccessException`|
|More than one row|`IncorrectResultSizeDataAccessException`|

---

## 🆚 `query()` vs `queryForObject()`

```mermaid
flowchart LR
    A[query()] --> B[Returns List<T>]
    B --> C[0 rows = empty list]
    B --> D[Many rows allowed]

    E[queryForObject()] --> F[Returns single T]
    F --> G[0 rows = Exception]
    F --> H[>1 row = Exception]
```

---

## 🧑‍💻 Real-World Use Case

### Fetching a user by unique email

```java
User user = jdbcTemplate.queryForObject(
    "SELECT * FROM users WHERE email = ?",
    new UserRowMapper(),
    email
);
```

Since email is unique, we expect exactly one row.

---

## 🎯 Interview-Ready Definition

> `queryForObject()` is a JdbcTemplate method used when a SQL query must return exactly one row. It maps either a single column to a simple type or an entire row to an object using a RowMapper. It throws exceptions if zero or multiple rows are returned.

---

# 📌 Common & Tricky Interview Questions

### ❓ What happens if no record is found?

➡️ `EmptyResultDataAccessException`

### ❓ What if more than one record exists?

➡️ `IncorrectResultSizeDataAccessException`

### ❓ How do you safely handle optional results?

➡️ Use `query()` and check list size, or catch `EmptyResultDataAccessException`.

### ❓ When should you avoid `queryForObject()`?

➡️ When result count is uncertain.

### ❓ Can it be used without RowMapper?

➡️ Yes, for single-column scalar values like COUNT or MAX.

---

Good catch 👌  
Next time I skip a diagram, you officially have permission to yell “MERMAID WHERE?” 🧜‍♀️
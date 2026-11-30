---
notion_page_id: 3f5db6aa-17a8-8121-b72d-c0187551a346
---
Think of a database **Index** like the **Index at the back of a textbook**.

If you want to find the word "Polymorphism" in a 500-page book, you don't read every page from the start (that's a **Full Table Scan**). Instead, you flip to the back, find "P", get the page number, and jump straight there.

---

### Why should you create an Index?

1. **Speed (The "Search" Factor):** Without an index, the DB must look at every single row to find a match. With an index, search time drops from $O(n)$ to $O(\log n)$.
    
2. **Sorting:** Indexes store data in a specific order. If you often run `ORDER BY created_at`, an index on that column makes the sort nearly instant.
    
3. **Uniqueness:** Unique indexes ensure that no two rows have the same value (like an `email` or `username`).
    

---

### How to create an Index

In a standard SQL database (PostgreSQL, MySQL, SQL Server), you use the `CREATE INDEX` command.

#### 1. Basic Single-Column Index

Use this for columns you frequently use in `WHERE` clauses.

SQL

```
CREATE INDEX idx_user_email ON users(email);
```

#### 2. Composite (Multi-Column) Index

Use this if you frequently filter by two things at once, like `first_name` AND `last_name`.

SQL

```
CREATE INDEX idx_user_full_name ON users(last_name, first_name);
```

> **Note:** The order matters! This index helps if you search by `last_name` or `last_name + first_name`, but it won't help if you search _only_ by `first_name`.

#### 3. Unique Index

This does two things: speeds up searches and prevents duplicate data.

SQL

```
CREATE UNIQUE INDEX idx_unique_username ON users(username);
```

---

### The "Catch": When NOT to Index

Indexing isn't free. There is a trade-off:

- **Slower Writes:** Every time you `INSERT`, `UPDATE`, or `DELETE`, the database has to update the index too. If a table has 10 indexes, one "save" becomes 11 "writes."
    
- **Disk Space:** Indexes are separate files. On massive tables, indexes can take up gigabytes of space.
    
- **Small Tables:** If a table only has 50 rows, the database can scan it so fast that an index actually adds unnecessary overhead.
    

---

### Pro-Tip: Spring Boot & JPA

If you are using Spring Boot with Hibernate, you don't have to write the SQL manually. You can define the index directly on your `@Entity` class:

Java

```
@Entity
@Table(name = "users", indexes = {
    @Index(name = "idx_user_email", columnList = "email", unique = true)
})
public class User {
    private String email;
    // ...
}
```

### How do I know if I need one?

Run your query with the prefix **`EXPLAIN ANALYZE`** (in Postgres/MySQL). It will tell you if the database is doing a "Seq Scan" (Slow) or an "Index Scan" (Fast).

Would you like me to explain the **`EXPLAIN`** plan output so you can see exactly how your database is searching for your data?
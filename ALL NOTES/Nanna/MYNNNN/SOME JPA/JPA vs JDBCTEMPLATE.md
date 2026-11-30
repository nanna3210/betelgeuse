---
notion_page_id: 3f5db6aa-17a8-81a2-9507-d47283d2560c
---
Not exactly — **JPA does not literally call `JdbcTemplate` under the hood**, but both ultimately rely on JDBC at the lowest level.

Here’s the breakdown:

---

## **1️⃣ JPA Stack (Under the Hood)**

When you use JPA (like Hibernate, EclipseLink, etc.):

1. You call a method like:
    
    ```java
    entityManager.find(User.class, 1);
    ```
    
2. JPA provider (e.g., Hibernate) translates this **entity-based operation** into **SQL**.
    
3. The JPA provider uses JDBC directly (via `java.sql.Connection`, `PreparedStatement`, etc.) to execute that SQL.
    
4. JDBC talks to the database driver and gets a `ResultSet`.
    
5. The JPA provider maps the `ResultSet` into your entity objects.
    

📌 **Note**: This process is **ORM-driven** and **does not** involve Spring’s `JdbcTemplate` at all — unless you explicitly integrate them.

---

## **2️⃣ JdbcTemplate Stack**

When you use `JdbcTemplate`:

1. You write the SQL yourself.
    
2. `JdbcTemplate` uses a `DataSource` to get a JDBC `Connection`.
    
3. Executes the query using `PreparedStatement`.
    
4. Maps rows manually or with a `RowMapper`.
    
5. Returns the results to you.
    

📌 **Note**: Here you **control the SQL**, unlike JPA where the provider generates it (unless you use `@Query` or native queries).

---

## **3️⃣ Key Difference**

- **JPA** → Object-oriented abstraction over JDBC.
    
    - You work with entities and relationships.
        
    - SQL generation is handled by the provider.
        
    - Lifecycle, caching, dirty checking, etc., are automatic.
        
- **JdbcTemplate** → SQL-oriented abstraction over JDBC.
    
    - You work directly with SQL.
        
    - No entity lifecycle or ORM features.
        
    - Just a helper for executing SQL and mapping results.
        

---

## **4️⃣ Where They Meet**

While JPA doesn’t use `JdbcTemplate` internally, you can **mix them** in a Spring project:

- Use **JPA** for most ORM-based queries.
    
- Use **JdbcTemplate** for:
    
    - Complex queries JPA can’t handle efficiently.
        
    - Bulk updates/inserts.
        
    - Raw performance-sensitive operations.
        

---

✅ **Summary**

- JPA → Uses JDBC directly, not `JdbcTemplate`.
    
- `JdbcTemplate` → Also uses JDBC directly.
    
- Both end up calling the **database driver via JDBC**.
    
- They’re **parallel abstractions**, not dependent on each other.
    

---

If you want, I can **draw you a flow diagram** showing how `JpaRepository` and `JdbcTemplate` both end up at the JDBC driver — but take completely different routes to get there. That makes this clearer visually.
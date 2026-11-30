---
notion_page_id: 3f5db6aa-17a8-8173-8c5e-e8eb4c92b78c
---

Great question 👍 Let’s break down **database indexing** in a simple but detailed way.

---

# ⚡ What is Database Indexing?

- An **index** is like a **lookup table** that speeds up data retrieval in a database.
    
- Instead of scanning the entire table (**full table scan**), the database uses the index to quickly locate rows.
    
- Think of it like the **index in the back of a book** → instead of reading every page, you jump directly to the page number.
    

---

# 🔑 How Indexing Works

- Most databases use a **B-Tree (Balanced Tree)** structure for indexes.
    
- When you query, the database searches through the **tree structure** instead of scanning row by row.
    
- This reduces time complexity from **O(n)** (full scan) → **O(log n)** (tree search).
    

---

# 📊 Types of Indexes

1. **Primary Index**
    
    - Created automatically on the **primary key**.
        
    - Ensures uniqueness and fast access.
        
2. **Unique Index**
    
    - Ensures values in a column are unique (e.g., email, username).
        
3. **Composite Index**
    
    - Index on **multiple columns** (e.g., `(first_name, last_name)`).
        
4. **Clustered Index**
    
    - Determines the **physical order of data** in the table.
        
    - Each table can have **only one clustered index** (usually primary key).
        
5. **Non-Clustered Index**
    
    - Stores a **separate structure** that points to the actual row in the table.
        
    - A table can have **multiple non-clustered indexes**.
        
6. **Full-Text Index**
    
    - Special type for searching text efficiently (`MATCH` in MySQL, `tsvector` in PostgreSQL).
        
7. **Hash Index**
    
    - Uses **hashing** instead of B-Trees (fast equality lookup, but not good for ranges).
        

---

# ⚖️ Advantages of Indexing

✅ Faster **SELECT queries** (esp. on large tables).  
✅ Efficient **WHERE**, **JOIN**, **ORDER BY**, **GROUP BY**.  
✅ Reduces disk I/O by narrowing search space.

---

# ⚠️ Disadvantages of Indexing

❌ Slower **INSERT**, **UPDATE**, **DELETE** → because indexes must also be updated.  
❌ Uses **extra storage space**.  
❌ Poorly chosen indexes can **hurt performance** instead of helping.

---

# 🛠 Example in SQL (MySQL/Postgres)

```sql
-- Create an index on "email"
CREATE INDEX idx_user_email ON users(email);

-- Composite index on (last_name, first_name)
CREATE INDEX idx_user_name ON users(last_name, first_name);

-- Drop an index
DROP INDEX idx_user_email;
```

---

# 🔍 Example Query Optimization

Without index:

```sql
SELECT * FROM users WHERE email = 'nanna@example.com';
```

👉 Full table scan (slow if millions of rows).

With index on `email`:  
👉 O(log n) lookup in B-Tree (very fast).

---

# 📊 Mermaid Visualization

```mermaid
flowchart TD
    A[Table: Users] --> B[Full Scan: Check each row]
    A --> C[Index on email]
    C --> D[Directly find row with matching email]
```

---

👉 Nanna, do you want me to also show you **how to create and use indexes in Spring Boot JPA/Hibernate** (via `@Index` or `@Column(unique=true)` annotations)?